"""Generate a small synthetic PNG MBTiles fixture; optionally stage to debug Android.
No Sentinel data, no network, no modification of the normal basemap.
"""
import argparse
from contextlib import closing
import hashlib
import math
from pathlib import Path
import re
import sqlite3
import struct
import subprocess
import tempfile
import uuid
import zlib

APP = 'mx.aurabeh.luum'
BOUNDS = (-91, 19, -88, 22)


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def png(x, y, z):
    # High-contrast synthetic checkerboard, with tile boundaries and center cross.
    # No geographical meaning. The colors expose inverted/missing rows visually.
    base = (40 + (x % 4) * 45, 55 + (y % 4) * 43, 70 + (z % 4) * 40)
    rows = []
    for j in range(256):
        row = bytearray([0])
        for i in range(256):
            if min(i, j, 255-i, 255-j) < 3:
                color = (245, 245, 245)
            elif abs(i-128) < 2 or abs(j-128) < 2:
                color = (20, 20, 20)
            elif (i//32 + j//32) % 2:
                color = base
            else:
                color = tuple(min(255, c+35) for c in base)
            row.extend(color)
        rows.append(row)
    def chunk(name, payload):
        return (struct.pack('>I', len(payload)) + name + payload +
                struct.pack('>I', zlib.crc32(name + payload) & 0xffffffff))
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB',256,256,8,2,0,0,0)) +
            chunk(b'IDAT', zlib.compress(b''.join(rows), 9)) + chunk(b'IEND', b''))


def xy(lon, lat, z):
    n = 2**z
    return (int((lon+180)/360*n), int((1-math.asinh(math.tan(math.radians(lat)))/math.pi)/2*n))


def generate(output):
    output.parent.mkdir(parents=True, exist_ok=True)
    require(not output.exists() and not output.is_symlink(), 'El archivo de salida ya existe')
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        path = Path(temp)/'fixture.mbtiles'
        with closing(sqlite3.connect(path)) as db, db:
            db.executescript('CREATE TABLE metadata (name TEXT PRIMARY KEY, value TEXT NOT NULL);'
                'CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB NOT NULL,'
                'PRIMARY KEY(zoom_level,tile_column,tile_row));')
            db.executemany('INSERT INTO metadata VALUES (?,?)', {
                'name':'Luum QA synthetic raster', 'type':'baselayer', 'version':'1.0', 'format':'png',
                'description':'Synthetic test pattern, not satellite imagery', 'attribution':'QA synthetic raster',
                'bounds':','.join(map(str,BOUNDS)), 'center':'-89.45,20.65,8', 'minzoom':'6','maxzoom':'10'
            }.items())
            west,south,east,north = BOUNDS
            for z in range(6,11):
                x0,y0 = xy(west,north,z)
                x1,y1 = xy(east,south,z)
                for x in range(x0,x1+1):
                    for y in range(y0,y1+1):
                        db.execute('INSERT INTO tiles VALUES (?,?,?,?)',(z,x,2**z-1-y,png(x,y,z)))
            count = db.execute('SELECT count(*) FROM tiles').fetchone()[0]
            require(db.execute('PRAGMA quick_check').fetchall()==[('ok',)],'SQLite corrupto')
        require(path.stat().st_size < 32*1024*1024,'Fixture excede presupuesto')
        # Exclusive creation; no replacement of an existing fixture.
        with path.open('rb') as source, output.open('xb') as dest:
            dest.write(source.read())
    print(f'QA_RASTER_TILES={count} BYTES={output.stat().st_size}')


def inspect(path):
    require(path.is_file() and not path.is_symlink() and 0 < path.stat().st_size <= 32*1024*1024,'Fixture no disponible')
    with closing(sqlite3.connect(path.resolve().as_uri()+'?mode=ro',uri=True)) as db:
        require(db.execute('PRAGMA quick_check').fetchall()==[('ok',)],'SQLite corrupto')
        meta=dict(db.execute('SELECT name,value FROM metadata'))
        require(meta.get('name')=='Luum QA synthetic raster' and meta.get('format')=='png','No es fixture sintético')
        require(db.execute('SELECT min(zoom_level),max(zoom_level),count(*) FROM tiles').fetchone()[:2]==(6,10),'Zoom incorrecto')
        for (data,) in db.execute('SELECT tile_data FROM tiles'):
            require(data[:8]==b'\x89PNG\r\n\x1a\n' and data[16:24]==struct.pack('>II',256,256),'PNG incorrecto')
    return digest(path)


def stage(path, sha, device, adb):
    cmd=[adb,'-s',device]
    shell=cmd+['shell','-T']
    def run(s): subprocess.run(shell+[s],check=True)
    home=subprocess.check_output(shell+[f'run-as {APP} pwd'],text=True).strip()
    require(re.fullmatch(r'/data/(?:user/\d+|data)/mx\.aurabeh\.luum',home),'Ruta Android inesperada')
    target=f'files/qa-raster-{sha}.mbtiles'
    pending=f'files/.qa-raster-{uuid.uuid4().hex}.pending'
    remote='/data/local/tmp/luum-raster-'+uuid.uuid4().hex+'.mbtiles'
    try:
        # Reuse identical, already staged content without overwriting it.
        existing=subprocess.run(shell+[f'run-as {APP} sha256sum {target}'],capture_output=True,text=True)
        if existing.returncode==0:
            require(existing.stdout.split()[0]==sha,'Fixture existente corrupto; no se sobrescribe')
            return
        run(f"run-as {APP} sh -c 'mkdir -p files && test ! -e {target} && test ! -e {pending}'")
        subprocess.run(cmd+['push',str(path),remote],check=True)
        run(f'cat {remote} | run-as {APP} sh -c "cat > {pending}"')
        actual=subprocess.check_output(shell+[f'run-as {APP} sha256sum {pending}'],text=True).split()[0]
        require(actual==sha,'Transferencia corrupta')
        run(f"run-as {APP} sh -c 'test ! -e {target} && mv {pending} {target}'")
    finally:
        subprocess.run(shell+[f'rm -f {remote}'],check=False)
        subprocess.run(shell+[f'run-as {APP} rm -f {pending}'],check=False)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--device')
    p.add_argument('--adb',default='adb')
    a=p.parse_args()
    if not a.output.exists(): generate(a.output)
    sha=inspect(a.output)
    if a.device: stage(a.output,sha,a.device,a.adb)
    print('LUUM_QA_RASTER_SHA256='+sha)

if __name__=='__main__':
    main()
