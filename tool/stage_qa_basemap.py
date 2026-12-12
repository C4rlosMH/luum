"""Stage a locally generated OpenMapTiles MBTiles archive on a debug Android.
No tile requests or overwrite of an installed package. Optional private publication staging.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import sqlite3
import subprocess
import tarfile
import tempfile
import uuid

APP = 'mx.aurabeh.luum'
LIMIT = 1024 ** 3
LAYERS = {'landuse', 'landcover', 'park', 'water', 'waterway', 'boundary',
          'transportation', 'building', 'place'}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def inspect_tiles(path):
    require(path.is_file() and not path.is_symlink(), 'MBTiles no disponible')
    require(not Path(str(path) + '-wal').exists(), 'Cierra el generador primero')
    with sqlite3.connect(path.resolve().as_uri() + '?mode=ro', uri=True) as db:
        require(db.execute('PRAGMA quick_check').fetchall() == [('ok',)],
                'SQLite no íntegro')
        meta = dict(db.execute('SELECT name,value FROM metadata'))
        require(meta.get('format') == 'pbf', 'Se requieren teselas vectoriales PBF')
        layers = {item['id'] for item in json.loads(meta['json'])['vector_layers']}
        require(LAYERS <= layers, 'Esquema OpenMapTiles incompatible: ' + str(LAYERS-layers))
        count, low, high = db.execute(
            'SELECT count(*),min(zoom_level),max(zoom_level) FROM tiles').fetchone()
        require(count > 0 and low <= 4 and high >= 13, 'Rango de zoom insuficiente')
    print(f'MBTILES_OK tiles={count} zoom={low}-{high} bytes={path.stat().st_size}')
    return {'tiles': count, 'minzoom': low, 'maxzoom': high, 'bounds': meta.get('bounds')}


def prepare(args):
    tiles = args.mbtiles.resolve()
    info = inspect_tiles(tiles)
    fonts = args.fonts.resolve()
    glyphs = fonts / 'Noto Sans Regular'
    paths = {'territory.mbtiles': tiles, 'fonts/OFL.txt': fonts / 'OFL.txt'}
    for file in sorted(glyphs.glob('*.pbf')):
        if re.fullmatch(r'[0-9]+-[0-9]+\.pbf', file.name):
            paths[f'fonts/Noto Sans Regular/{file.name}'] = file
    require('fonts/Noto Sans Regular/0-255.pbf' in paths, 'Glifos latinos faltantes')
    require(len(paths) <= 260, 'Demasiados recursos')
    records = {}
    for name, path in paths.items():
        require(path.is_file() and not path.is_symlink() and path.stat().st_size > 0,
                'Recurso inválido: ' + name)
        records[name] = {'bytes': path.stat().st_size, 'sha256': sha(path)}
    require(sum(item['bytes'] for item in records.values()) <= LIMIT,
            'Paquete QA excede 1 GiB')
    manifest = json.dumps({'schema': 1, 'files': records, 'tiles': info,
                           'source': 'OpenStreetMap / OpenMapTiles; fonts: Protomaps Noto Sans OFL'},
                          sort_keys=True, separators=(',', ':')).encode()
    identity = hashlib.sha256(manifest).hexdigest()
    return paths, manifest, identity


def publish(args):
    paths, manifest, identity = prepare(args)
    root = args.publish_root.resolve()
    root.mkdir(parents=True, exist_ok=True)
    target = root / identity
    pending = root / (".pending-" + uuid.uuid4().hex)
    if target.exists():
        require(target.is_dir() and not target.is_symlink() and
                (target / 'manifest.json').read_bytes() == manifest,
                'Identidad existente incompatible')
        for name, record in json.loads(manifest)['files'].items():
            file = target / name
            require(file.is_file() and not file.is_symlink() and
                    file.stat().st_size == record['bytes'] and sha(file) == record['sha256'],
                    'Paquete existente corrupto: ' + name)
        print('AURA_BASEMAP_SHA256=' + identity)
        print('PACKAGE_DIR=' + str(target))
        return
    pending.mkdir()
    try:
        records = json.loads(manifest)["files"]
        for name, source in paths.items():
            dest = pending / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, dest)
            require(dest.stat().st_size == records[name]["bytes"] and
                    sha(dest) == records[name]["sha256"], "Copia corrupta: " + name)
        (pending / "manifest.json").write_bytes(manifest)
        require(not target.exists(), "Paquete ya preparado")
        pending.rename(target)
    finally:
        if pending.exists():
            shutil.rmtree(pending)
    print("AURA_BASEMAP_SHA256=" + identity)
    print("PACKAGE_DIR=" + str(target))


def stage(args):
    paths, manifest, identity = prepare(args)
    prefix = [args.adb, '-s', args.device]
    shell = prefix + ['shell', '-T']
    def run(command):
        subprocess.run(shell + [command], check=True)
    home = subprocess.check_output(shell + [f'run-as {APP} pwd'], text=True).strip()
    require(re.fullmatch(r'/data/(?:user/\d+|data)/mx\.aurabeh\.luum', home),
            'Ruta de aplicación inesperada')
    target = f'files/qa-basemap-{identity}'
    pending = f'files/qa-basemap-pending-{uuid.uuid4().hex}'
    remote = subprocess.check_output(shell + ['mktemp -d /data/local/tmp/luum-map-XXXXXXXX'],
                                     text=True).strip()
    require(re.fullmatch(r'/data/local/tmp/luum-map-[A-Za-z0-9]+', remote), 'Temporal inesperado')
    try:
        run(f"run-as {APP} sh -c 'test ! -e {target} && mkdir -p {pending}'")
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            mf = folder / 'manifest.json'
            mf.write_bytes(manifest)
            archive = folder / 'basemap.tar'
            with tarfile.open(archive, 'w', format=tarfile.USTAR_FORMAT) as tar:
                for name, path in paths.items():
                    tar.add(path, arcname=name, recursive=False)
                tar.add(mf, arcname='manifest.json', recursive=False)
            subprocess.run(prefix + ['push', str(archive), remote + '/basemap.tar'], check=True)
            expected = sha(archive)
            actual = subprocess.check_output(shell + [f'sha256sum {remote}/basemap.tar'], text=True).split()[0]
            require(expected == actual, 'Transferencia ADB corrupta')
            run(f'cat {remote}/basemap.tar | run-as {APP} tar -xf - -C {pending}')
            run(f"run-as {APP} sh -c 'test ! -e {target} && mv {pending} {target}'")
    finally:
        subprocess.run(shell + [f'rm -rf {remote}'], check=False)
        subprocess.run(shell + [f'run-as {APP} rm -rf {pending}'], check=False)
    print('QA_BASEMAP_SHA256=' + identity)
    print('ANDROID_DIR=' + home + '/' + target)
    print('El lector Dart verifica cada recurso antes de crear el mapa.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mbtiles', type=Path, required=True)
    parser.add_argument('--fonts', type=Path, required=True, help='Directorio fonts de basemaps-assets')
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--device')
    mode.add_argument('--publish-root', type=Path, help='Almacén privado de Aura beh')
    parser.add_argument('--adb', default='adb')
    args = parser.parse_args()
    if args.publish_root is not None:
        publish(args)
    else:
        stage(args)
