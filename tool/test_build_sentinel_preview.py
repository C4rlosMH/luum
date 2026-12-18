"""Offline unit tests. Synthetic pixels are test fixtures, never Sentinel data."""
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import sys
import tempfile
import unittest

sys.path.insert(0,str(Path(__file__).parent))
from build_sentinel_preview import (
    PreviewError, tile_xy, tile_bounds, tile_plan, validate_bounds,
    validate_product, build, sha256,
)

SCENE='S2B_MSIL2A_20260420T164859_N0512_R040_T16QDC_20260420T202444'
ROI=(-89.68,20.90,-89.58,21.02)


class SentinelPreviewTests(unittest.TestCase):
    def test_valid_scene_and_notice_year(self):
        self.assertEqual(validate_product(SCENE,5.5),('2026-04-20',2026))

    def test_rejects_non_l2a_invalid_scene_and_cloud_percent(self):
        for scene,cloud in [('S2B_MSIL1C_20260420T164859_N0512_R040_T16QDC_20260420T202444',3),
                            ('S2B_MSIL2A_NOTREAL',3),(SCENE,-1),(SCENE,101),(SCENE,float('nan'))]:
            with self.subTest(scene=scene,cloud=cloud),self.assertRaises((PreviewError,ValueError)):
                validate_product(scene,cloud)

    def test_bounded_region(self):
        validate_bounds(ROI)
        for b in [(-91,20,-90,21),(-89.9,20.9,-89.4,21),(-89.6,21,-89.6,21.1),
                  (-89.6,21,-89.5,float('nan'))]:
            with self.subTest(b=b),self.assertRaises(PreviewError):validate_bounds(b)

    def test_tile_xyz_tms_policy(self):
        x,y=tile_xy(-89.62,20.97,10)
        l,b,r,t=tile_bounds(x,y,10)
        from build_sentinel_preview import RADIUS
        import math
        self.assertLess(l,RADIUS*math.radians(-89.62))
        self.assertGreater(r,RADIUS*math.radians(-89.62))
        self.assertLess(b,t)
        self.assertGreaterEqual((1<<10)-1-y,0)

    def test_tile_budget(self):
        self.assertTrue(len(tile_plan(ROI,8,12))>0)
        with self.assertRaises(PreviewError):tile_plan((-89.9,20.8,-89.66,21.04),6,14)
        with self.assertRaises(PreviewError):tile_plan(ROI,7,15)

    def test_requires_operator_cloud_review(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(PreviewError):
                build(Path(d)/'missing.tif',Path(d)/'out',SCENE,3,ROI,reviewed_clouds=False)

    def test_rejects_missing_raster_with_explicit_review(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(PreviewError):
                build(Path(d)/'missing.tif',Path(d)/'out',SCENE,3,ROI,reviewed_clouds=True)

    def test_end_to_end_mbtiles_and_provenance(self):
        try:
            import numpy as np
            import rasterio
            from rasterio.transform import from_bounds
            from PIL import Image
        except ImportError:
            self.skipTest('Optional operator-only rasterio/numpy/Pillow unavailable')
        with tempfile.TemporaryDirectory() as d:
            source=Path(d)/'visualized_rgb.tif'
            dest=Path(d)/'sentinel-merida'
            with rasterio.open(source,'w',driver='GTiff',width=256,height=256,count=3,
                               crs='EPSG:4326',dtype='uint8',
                               transform=from_bounds(-89.75,20.85,-89.5,21.1,256,256)) as ds:
                for band in range(1,4):
                    data=np.fromfunction(lambda y,x: (x+3*y+band*51)%256,(256,256),dtype=int).astype('uint8')
                    ds.write(data,band)
            got=build(source,dest,SCENE,8.4,ROI,min_zoom=8,max_zoom=12,reviewed_clouds=True)
            self.assertEqual(got['state'],'CANDIDATE_NOT_INSTALLED')
            self.assertGreater(got['tile_count'],0)
            self.assertEqual(got['source_sha256'],sha256(source))
            self.assertEqual(got['rights_notice'],'Contains modified Copernicus Sentinel data 2026')
            self.assertEqual(json.loads(dest.with_suffix('.manifest.json').read_text('utf8'))['mbtiles_sha256'],
                             sha256(dest.with_suffix('.mbtiles')))
            with closing(sqlite3.connect(dest.with_suffix('.mbtiles'))) as db:
                self.assertEqual(db.execute('pragma quick_check').fetchone()[0],'ok')
                self.assertEqual(db.execute('select count(*) from tiles').fetchone()[0],got['tile_count'])
                row=db.execute('select tile_data from tiles limit 1').fetchone()[0]
                self.assertTrue(row.startswith(b'\x89PNG\r\n\x1a\n'))
                with Image.open(__import__('io').BytesIO(row)) as image:
                    self.assertEqual(image.size,(256,256))
                    self.assertEqual(image.mode,'RGBA')
            with self.assertRaises(PreviewError):
                build(source,dest,SCENE,8.4,ROI,min_zoom=8,max_zoom=12,reviewed_clouds=True)

    def test_rejects_uint16_geotiff(self):
        try:
            import numpy as np
            import rasterio
            from rasterio.transform import from_bounds
        except ImportError:self.skipTest('Optional operator-only rasterio/numpy unavailable')
        with tempfile.TemporaryDirectory() as d:
            source=Path(d)/'raw.tif'
            with rasterio.open(source,'w',driver='GTiff',width=64,height=64,count=3,
                               crs='EPSG:4326',dtype='uint16',
                               transform=from_bounds(-89.75,20.85,-89.5,21.1,64,64)) as ds:
                for band in range(1,4):ds.write(np.full((64,64),1000,dtype='uint16'),band)
            with self.assertRaises(PreviewError):
                build(source,Path(d)/'out',SCENE,5,ROI,min_zoom=8,max_zoom=9,reviewed_clouds=True)
            self.assertFalse((Path(d)/'out.mbtiles').exists())

if __name__=='__main__':unittest.main()
