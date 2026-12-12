"""Read-only QA bridge from the local Aura beh API to a debug device.
No publication, no credentials, no changes to backend or production storage.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile
import urllib.request
import zipfile

BASE = 'http://127.0.0.1:4000/api/v1'
LIMIT = 268435456

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        raise ValueError('Redirección no permitida en la API local')

OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect())

def require(value, message):
    if not value:
        raise ValueError(message)

def get_json(path):
    with OPENER.open(BASE + path, timeout=60) as response:
        require(response.status == 200, 'Respuesta inesperada')
        raw = response.read(16 * 1024 * 1024 + 1)
    require(len(raw) <= 16 * 1024 * 1024, 'Respuesta JSON demasiado grande')
    return json.loads(raw)

def inventory():
    rows = get_json('/offline/packages?system=tren-maya')
    require(isinstance(rows, list), 'Inventario no es una lista')
    return rows

def stage_device(device, folder):
    adb = ['adb', '-s', device, 'shell', '-T']
    app = 'mx.aurabeh.luum'
    home = subprocess.check_output(adb + [f'run-as {app} pwd'], text=True).strip()
    require(re.fullmatch(r'/data/(?:user/\d+|data)/mx\.aurabeh\.luum', home),
            'Ruta de aplicación inesperada: ' + home)
    # Unique, app-private QA directory; never touch existing app files.
    name = 'qa-real-' + folder.name.rsplit('-', 1)[-1]
    require(re.fullmatch(r'qa-real-[a-z0-9_]+', name), 'Nombre QA inválido')
    dest = 'files/' + name
    subprocess.run(adb + [f"run-as {app} sh -c 'mkdir -p {dest}'"], check=True)
    # Transfer via ADB sync, not Windows stdin. The remote shell (shell UID)
    # reads the staged file; run-as only writes its app-private destination.
    # A private, unique staging directory is removed even on failure.
    staging = subprocess.check_output(
        adb + ['mktemp -d /data/local/tmp/luum-qa-XXXXXXXX'], text=True
    ).strip()
    require(re.fullmatch(r'/data/local/tmp/luum-qa-[A-Za-z0-9]+', staging),
            'Ruta temporal ADB inesperada')
    try:
        for filename in ('metadata.json', 'catalog.zip'):
            local = folder / filename
            remote = staging + '/' + filename
            target = dest + '/' + filename
            with local.open('rb') as stream:
                verifier = hashlib.sha256()
                for chunk in iter(lambda: stream.read(1024 * 1024), b''):
                    verifier.update(chunk)
                expected_hash = verifier.hexdigest()
            expected_size = local.stat().st_size
            subprocess.run(['adb', '-s', device, 'push', str(local), remote],
                           check=True)
            subprocess.run(adb + [
                f"cat {remote} | run-as {app} sh -c 'cat > {target}'"
            ], check=True)
            actual_size = subprocess.check_output(
                adb + [f'run-as {app} wc -c {target}'], text=True
            ).split()[0]
            actual_hash = subprocess.check_output(
                adb + [f'run-as {app} sha256sum {target}'], text=True
            ).split()[0]
            require(actual_size == str(expected_size),
                    f'Android: tamaño incorrecto en {filename}')
            require(actual_hash.lower() == expected_hash,
                    f'Android: SHA-256 incorrecto en {filename}')
            print(f'ANDROID_VERIFIED {filename}: {actual_size} bytes SHA-256={actual_hash}')
    finally:
        subprocess.run(adb + [f'rm -rf {staging}'], check=True)
    print('ANDROID_IMPORT_DIR=' + home + '/' + dest)
    print(f'flutter run -t tool/real_catalog_preview.dart -d {device} --dart-define=LUUM_LOCAL_FONTS=true --dart-define=LUUM_REAL_IMPORT_DIR={home}/{dest}')

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--package-id')
    parser.add_argument('--device')
    args = parser.parse_args()
    pois = get_json('/cultural/pois')
    require(isinstance(pois, list), 'API cultural: respuesta inesperada')
    print('Lugares publicados en API cultural:', len(pois))
    rows = inventory()
    print('Paquetes publicados:', len(rows))
    for row in rows:
        print(row['id'], 'version=' + row['version'], 'tramo=' + str(row['sectionId']))
    require(rows, 'No hay paquetes publicados. No se sustituirán por datos de prueba.')
    # Prefer an explicitly selected package; otherwise a section for map QA.
    candidates = [r for r in rows if r['id'] == args.package_id] if args.package_id else sorted(
        rows, key=lambda r: (r['sectionId'] is None, r['id']))
    require(candidates, 'El paquete solicitado no figura en la publicación')
    selected = candidates[0]
    package_id = selected['id']
    require(re.fullmatch(r'[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}', package_id), 'ID inválido')
    require(selected['systemSlug'] == 'tren-maya' and selected['schemaVersion'] == 1, 'Contrato incompatible')
    size = int(selected['bytes'])
    digest = selected['sha256']
    require(0 < size <= LIMIT and re.fullmatch(r'[0-9a-f]{64}', digest), 'Metadatos inválidos')
    print('Seleccionado:', package_id, 'versión', selected['version'], 'bytes', size)
    folder = Path(tempfile.mkdtemp(prefix='luum-real-'))
    archive = folder / 'catalog.zip'
    checksum = hashlib.sha256()
    total = 0
    with OPENER.open(BASE + '/offline/packages/' + package_id + '/download', timeout=120) as response, archive.open('xb') as out:
        require(response.status == 200 and response.headers.get_content_type() == 'application/zip', 'Descarga inesperada')
        require(response.headers.get('X-Content-SHA256') == digest and response.headers.get('Content-Length') == str(size), 'Cabeceras inconsistentes')
        while True:
            data = response.read(1024 * 1024)
            if not data:
                break
            total += len(data)
            require(total <= size, 'Descarga excede tamaño declarado')
            checksum.update(data)
            out.write(data)
    require(total == size and checksum.hexdigest() == digest, 'Tamaño o SHA-256 incorrecto')
    require(selected in inventory(), 'La publicación cambió durante la descarga')
    # Diagnostic only; Flutter must independently perform full strict verification.
    with zipfile.ZipFile(archive) as z:
        info = z.getinfo('catalog.json')
        require(0 < info.file_size <= 67108864, 'Catálogo fuera de límite')
        with z.open(info) as stream:
            catalog = json.loads(stream.read(67108865))
    items = catalog['pois']
    print('Lugares en el paquete:', len(items))
    print('Estaciones:', len(catalog['stations']), 'Imágenes:', len(catalog['images']))
    for item in items[:5]:
        print('Lugar:', item['id'], item['name'])
    require(items, 'El paquete seleccionado no contiene lugares. Prueba otro alcance publicado con --package-id.')
    (folder / 'metadata.json').write_text(json.dumps(selected, ensure_ascii=False), encoding='utf-8')
    print('SHA-256 comprobado:', digest)
    print('PC_IMPORT_DIR=' + str(folder))
    if args.device:
        stage_device(args.device, folder)

if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, zipfile.BadZipFile, subprocess.SubprocessError) as error:
        raise SystemExit('AURA_BEH_QA: ' + str(error)) from None
