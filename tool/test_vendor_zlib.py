"""Synthetic tests for the import utility; not a test of upstream zlib."""
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile
import vendor_zlib as vendor


class VendorTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.archive = self.root / "fixture.zip"
        self.dest = self.root / "vendor"

    def fixture(self, omitted=None, bad_version=False):
        with zipfile.ZipFile(self.archive, "w") as z:
            for name in vendor.FILES:
                if name == omitted:
                    continue
                data = b"synthetic"
                if name == "zlib.h":
                    data = b'#define ZLIB_VERSION "1.3"\n' if bad_version else b'#define ZLIB_VERSION "1.4"\n'
                if name == "LICENSE":
                    data = b"synthetic Gailly Adler permission"
                z.writestr("zlib-1.4/" + name, data)
            z.writestr("../../outside.txt", b"must never extract")
        return vendor.sha(self.archive.read_bytes())

    def collect_fixture(self, **kwargs):
        digest = self.fixture(**kwargs)
        with patch.object(vendor, "EXPECTED_SHA256", digest):
            return vendor.collect(self.archive)

    def test_import_and_repeat(self):
        expected = self.collect_fixture()
        vendor.install(self.dest, expected)
        vendor.install(self.dest, expected)
        vendor.verify(self.dest, expected)
        self.assertEqual(len(list(self.dest.iterdir())), len(vendor.FILES) + 2)
        self.assertFalse((self.root / "outside.txt").exists())

    def test_bad_archive_hash(self):
        self.fixture()
        with self.assertRaises(ValueError):
            vendor.collect(self.archive)

    def test_missing_file(self):
        with self.assertRaises(ValueError):
            self.collect_fixture(omitted="inflate.c")

    def test_wrong_version(self):
        with self.assertRaises(ValueError):
            self.collect_fixture(bad_version=True)

    def test_tampering_does_not_overwrite(self):
        expected = self.collect_fixture()
        vendor.install(self.dest, expected)
        changed = self.dest / "inflate.c"
        changed.write_bytes(b"changed")
        with self.assertRaises(ValueError):
            vendor.install(self.dest, expected)
        self.assertEqual(changed.read_bytes(), b"changed")

    def test_extra_file_rejected(self):
        expected = self.collect_fixture()
        vendor.install(self.dest, expected)
        (self.dest / "extra.c").write_bytes(b"extra")
        with self.assertRaises(ValueError):
            vendor.verify(self.dest, expected)


if __name__ == "__main__":
    unittest.main()
