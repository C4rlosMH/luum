#!/usr/bin/env python3
"""Offline, operator-side GeoTIFF -> small Sentinel-2 L2A preview MBTiles.

No network, credentials, app/database access, automatic attribution proof or staging.
The operator must supply a genuine Copernicus Browser *visualized* RGB GeoTIFF,
a Copernicus product identifier, and explicit visual cloud review.

Requires rasterio, numpy and Pillow in an isolated geospatial-tool environment;
none of these is an app dependency.
"""

from __future__ import annotations

import argparse
from contextlib import closing
from datetime import datetime, timezone
import hashlib
import io
import json
import math
import os
from pathlib import Path
import re
import shutil
import sqlite3
import tempfile

RADIUS = 6378137.0
MAX_INPUT_BYTES = 256 * 1024 * 1024
MAX_OUTPUT_BYTES = 32 * 1024 * 1024
MAX_PIXELS = 4096 * 4096
MAX_TILES = 180
REGION = (-90.0, 20.5, -89.0, 21.5)  # Mérida pilot guardrail, not product coverage
SCENE_RE = re.compile(
    r'^S2[ABC]_MSIL2A_([0-9]{8})T[0-9]{6}_N[0-9]{4}_R[0-9]{3}_T[0-9A-Z]{5}_[0-9]{8}T[0-9]{6}$'
)


class PreviewError(ValueError):
    pass


def require(condition: bool, explanation: str) -> None:
    if not condition:
        raise PreviewError(explanation)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def validate_product(product_id: str, cloud_percent: float) -> tuple[str, int]:
    match = SCENE_RE.fullmatch(product_id)
    require(match is not None, 'Identificador Sentinel-2 L2A completo inválido.')
    try:
        date = datetime.strptime(match.group(1), '%Y%m%d').date()
    except ValueError as exc:
        raise PreviewError('Fecha de escena imposible.') from exc
    require(date.year >= 2017 and date <= datetime.now(timezone.utc).date(),
            'Fecha de escena L2A no válida.')
    require(math.isfinite(cloud_percent) and 0 <= cloud_percent <= 100,
            'Porcentaje de nubes inválido.')
    return date.isoformat(), date.year


def validate_bounds(bounds: tuple[float, float, float, float]) -> None:
    w, s, e, n = bounds
    require(all(math.isfinite(x) for x in bounds), 'Límites no finitos.')
    require(w < e and s < n and e-w <= 0.25 and n-s <= 0.25,
            'Recorte excede el primer piloto (0.25° por eje).')
    require(REGION[0] <= w and s >= REGION[1] and e <= REGION[2] and n <= REGION[3],
            'Recorte fuera de la ventana piloto Mérida.')


def tile_xy(lon: float, lat: float, zoom: int) -> tuple[int, int]:
    n = 1 << zoom
    return (min(n-1, max(0, math.floor((lon + 180) / 360 * n))),
            min(n-1, max(0, math.floor((1 - math.asinh(math.tan(math.radians(lat))) / math.pi) * n / 2))))


def tile_bounds(x: int, y: int, z: int) -> tuple[float, float, float, float]:
    n = 1 << z
    full = 2 * math.pi * RADIUS
    w = -math.pi * RADIUS + x * full/n
    e = w + full/n
    top = math.pi * RADIUS - y * full/n
    bottom = top - full/n
    return w, bottom, e, top


def tile_plan(bounds: tuple[float, float, float, float], min_zoom: int, max_zoom: int):
    require(6 <= min_zoom <= max_zoom <= 14, 'Zoom piloto fuera de [6,14].')
    validate_bounds(bounds)
    plan = []
    for z in range(min_zoom, max_zoom+1):
        x0, y0 = tile_xy(bounds[0], bounds[3], z)
        x1, y1 = tile_xy(bounds[2] - 1e-11, bounds[1] + 1e-11, z)
        for x in range(x0, x1+1):
            for y in range(y0, y1+1):
                plan.append((z,x,y))
                require(len(plan) <= MAX_TILES, 'Demasiadas teselas (>180). Reducir área o zoom.')
    return plan


def _rgb_geotiff(path: Path):
    """Open only for use inside context manager; checks are performed by caller."""
    try:
        import rasterio
    except ImportError as exc:
        raise PreviewError('Falta rasterio: instala las herramientas en un venv separado.') from exc
    return rasterio.open(path)


def _convert(src, db, bounds, plan):
    import numpy as np
    from PIL import Image
    import rasterio
    from rasterio.enums import Resampling
    from rasterio.transform import from_bounds
    from rasterio.warp import reproject, transform_bounds

    require(src.crs is not None and src.transform is not None,
            'GeoTIFF sin georreferenciación CRS/transform.')
    require(src.count in (3,4) and src.dtypes[:3] == ('uint8',)*3,
            'Se requiere GeoTIFF RGB visualizado de 8 bits (3 o 4 bandas).')
    require(src.width > 0 and src.height > 0 and src.width*src.height <= MAX_PIXELS,
            'GeoTIFF excede 16.7 millones de píxeles.')
    colors = tuple(x.name for x in src.colorinterp[:3])
    require(colors == ('red','green','blue'),
            'Orden RGB no certificado: exporta la capa Visualized True Color a GeoTIFF 8 bits.')
    try:
        sw, ss, se, sn = transform_bounds(src.crs, 'EPSG:4326', *src.bounds, densify_pts=11)
    except Exception as exc:
        raise PreviewError('No se puede transformar georreferencia a WGS84.') from exc
    w,s,e,n = bounds
    eps = 2e-5
    require(sw <= w+eps and ss <= s+eps and se >= e-eps and sn >= n-eps,
            'El GeoTIFF no cubre todo el recorte solicitado.')

    mask = src.dataset_mask()  # bounded by MAX_PIXELS
    require(np.any(mask), 'El GeoTIFF no contiene píxeles válidos.')
    west_m = RADIUS*math.radians(w)
    east_m = RADIUS*math.radians(e)
    south_m = RADIUS*math.log(math.tan(math.pi/4 + math.radians(s)/2))
    north_m = RADIUS*math.log(math.tan(math.pi/4 + math.radians(n)/2))
    count = 0
    for z,x,y in plan:
        left,bottom,right,top = tile_bounds(x,y,z)
        dst_transform = from_bounds(left,bottom,right,top,256,256)
        pixels = np.zeros((4,256,256),dtype=np.uint8)
        for band in range(1,4):
            reproject(source=rasterio.band(src,band), destination=pixels[band-1],
                      dst_transform=dst_transform, dst_crs='EPSG:3857',
                      resampling=Resampling.bilinear, dst_nodata=0)
        reproject(source=mask, destination=pixels[3],
                  src_transform=src.transform, src_crs=src.crs,
                  dst_transform=dst_transform, dst_crs='EPSG:3857',
                  src_nodata=0, dst_nodata=0, resampling=Resampling.nearest)
        xs = left+(np.arange(256)+0.5)*(right-left)/256
        ys = top-(np.arange(256)+0.5)*(top-bottom)/256
        visible = ((xs>=west_m)&(xs<=east_m))[None,:] & ((ys>=south_m)&(ys<=north_m))[:,None]
        pixels[3][~visible] = 0
        if not np.any(pixels[3]):
            continue
        rgba = np.moveaxis(pixels, 0, 2)
        out = io.BytesIO()
        Image.fromarray(rgba, mode='RGBA').save(out, 'PNG', optimize=True)
        db.execute('INSERT INTO tiles (zoom_level,tile_column,tile_row,tile_data) VALUES (?,?,?,?)',
                   (z,x,((1<<z)-1-y),out.getvalue()))
        count += 1
    require(count > 0, 'El recorte no produjo teselas.')
    return count, {'width':src.width,'height':src.height,'crs':str(src.crs),
                   'channels':list(colors), 'source_bounds_wgs84':[sw,ss,se,sn]}


def build(input_path: Path, prefix: Path, product_id: str, cloud_percent: float,
          bounds: tuple[float,float,float,float], min_zoom: int=8,
          max_zoom: int=14, reviewed_clouds: bool=False) -> dict:
    require(reviewed_clouds, 'Revisión visual de nubes obligatoria (--reviewed-clouds).')
    observation,year = validate_product(product_id,cloud_percent)
    plan = tile_plan(bounds,min_zoom,max_zoom)
    require(input_path.is_file() and not input_path.is_symlink() and
            0 < input_path.stat().st_size <= MAX_INPUT_BYTES, 'GeoTIFF ausente o fuera de presupuesto.')
    output = prefix.with_suffix('.mbtiles')
    manifest = prefix.with_suffix('.manifest.json')
    require(prefix.parent.is_dir() and output != input_path,
            'Directorio de salida inexistente o salida igual a entrada.')
    require(not output.exists() and not manifest.exists() and
            not output.is_symlink() and not manifest.is_symlink(),
            'Salida existente; no se sobrescribe.')
    # No assets are ever written into the Lúum Git worktree.
    repo = Path(__file__).resolve().parent.parent
    require(not output.resolve().is_relative_to(repo) and
            not manifest.resolve().is_relative_to(repo),
            'Guardar los binarios fuera del repositorio Lúum.')
    input_digest=sha256(input_path)
    with tempfile.TemporaryDirectory(prefix='luum-sentinel-',dir=prefix.parent) as td:
        local=Path(td)/'candidate.mbtiles'
        with closing(sqlite3.connect(local)) as db, db:
            db.executescript('''CREATE TABLE metadata (name TEXT PRIMARY KEY,value TEXT NOT NULL);
                 CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER,
                 tile_row INTEGER, tile_data BLOB NOT NULL,
                 PRIMARY KEY(zoom_level,tile_column,tile_row));''')
            with _rgb_geotiff(input_path) as src:
                tile_count,geo=_convert(src,db,bounds,plan)
            meta={'name':'Lúum Sentinel-2 L2A preview (operator QA)',
                  'type':'baselayer','version':'1.0','format':'png',
                  'attribution':f'Contains modified Copernicus Sentinel data {year}',
                  'bounds':','.join(map(str,bounds)),
                  'minzoom':str(min_zoom),'maxzoom':str(max_zoom),
                  'description':'Real imagery candidate; validation and provenance pending native QA'}
            db.executemany('INSERT INTO metadata VALUES (?,?)',meta.items())
            require(db.execute('PRAGMA quick_check').fetchall() == [('ok',)],
                    'MBTiles no pasó quick_check.')
        size=local.stat().st_size
        require(0<size<=MAX_OUTPUT_BYTES,'El MBTiles excede 32 MiB. Reducir el área.')
        with closing(sqlite3.connect(f'file:{local.as_posix()}?mode=ro',uri=True)) as db:
            count=db.execute('SELECT COUNT(*) FROM tiles').fetchone()[0]
            require(count==tile_count,'Contador MBTiles incoherente.')
        result={
          'schema':1,'state':'CANDIDATE_NOT_INSTALLED',
          'collection':'Sentinel-2 L2A','product_id':product_id,
          'observation_date':observation,'cloud_percent_product':cloud_percent,
          'aoi_cloud_review':'operator visual review; no SCL masking in this tool',
          'visualization':'Copernicus Browser Visualized True Color RGB (B04/B03/B02)',
          'rights_notice':f'Contains modified Copernicus Sentinel data {year}',
          'source_sha256':input_digest,'source_bytes':input_path.stat().st_size,
          'requested_bounds_wgs84':list(bounds), 'tile_zoom_min':min_zoom,
          'tile_zoom_max':max_zoom,'tile_count':tile_count,
          'mbtiles_sha256':sha256(local),'mbtiles_bytes':size,
          'raster':geo,
          'copernicus_browser':'https://dataspace.copernicus.eu/browser/',
          'legal_notice':'https://sentinels.copernicus.eu/documents/247904/690755/Sentinel_Data_Legal_Notice',
        }
        payload=json.dumps(result,indent=2,sort_keys=True,ensure_ascii=False)+'\n'
        # Exclusive writes; if JSON fails, remove the artifact created by us.
        with output.open('xb') as dest, local.open('rb') as src:
            shutil.copyfileobj(src,dest,1024*1024)
        try:
            with manifest.open('x',encoding='utf-8') as dest:dest.write(payload)
        except BaseException:
            output.unlink(missing_ok=True)
            raise
    return result


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--input',type=Path,required=True,help='GeoTIFF RGB visualized from Copernicus Browser')
    ap.add_argument('--output-prefix',type=Path,required=True,help='Output files outside git: .mbtiles and .manifest.json')
    ap.add_argument('--product-id',required=True,help='Complete S2A/S2B/S2C MSIL2A scene ID')
    ap.add_argument('--cloud-percent',type=float,required=True)
    ap.add_argument('--bounds',type=float,nargs=4,metavar=('W','S','E','N'),required=True)
    ap.add_argument('--reviewed-clouds',action='store_true',help='Operator visually reviewed the AOI for clouds')
    ap.add_argument('--minzoom',type=int,default=8)
    ap.add_argument('--maxzoom',type=int,default=14)
    args=ap.parse_args()
    try:
        result=build(args.input,args.output_prefix,args.product_id,args.cloud_percent,
                     tuple(args.bounds),args.minzoom,args.maxzoom,args.reviewed_clouds)
    except (PreviewError,OSError,sqlite3.Error) as exc:
        raise SystemExit(f'SENTINEL_QA_REJECTED: {exc}') from None
    print('SENTINEL_QA_STATE='+result['state'])
    print('SENTINEL_QA_MB_SHA256='+result['mbtiles_sha256'])
    print('SENTINEL_QA_TILES='+str(result['tile_count']))
    print('SENTINEL_QA_BYTES='+str(result['mbtiles_bytes']))


if __name__=='__main__':main()
