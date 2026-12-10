"""Independent corpus verification with Python zlib and an optional compiled C probe.
Run from repository root: python tool/prototypes/strict_deflate/verify_probe.py [probe]
The fixtures contain only small synthetic archives. No archive is extracted.
"""
import base64
import io
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import zipfile
import zlib

ROOT = Path(__file__).resolve().parents[3]
fixtures = json.loads((ROOT / 'tool/fixtures/deflate_termination.json').read_text(encoding='utf-8'))
probe = str(Path(sys.argv[1]).resolve()) if len(sys.argv) > 1 else None
passed = 0
with tempfile.TemporaryDirectory(prefix='luum-deflate-') as temp:
    for case in fixtures:
        archive = base64.b64decode(case['zipBase64'], validate=True)
        with zipfile.ZipFile(io.BytesIO(archive)) as z:
            info = z.getinfo('catalog.json')
            offset = info.header_offset
            name_len, extra_len = struct.unpack_from('<HH', archive, offset + 26)
            start = offset + 30 + name_len + extra_len
            raw = archive[start:start + info.compress_size]
            assert info.compress_type == 8 and len(raw) == info.compress_size
        decoder = zlib.decompressobj(-15)
        try:
            output = decoder.decompress(raw, info.file_size + 1)
            accepted = (decoder.eof and not decoder.unused_data and not decoder.unconsumed_tail
                        and len(output) == info.file_size and zlib.crc32(output) == info.CRC)
            same_output = len(output) == info.file_size and zlib.crc32(output) == info.CRC
        except zlib.error:
            accepted = False
            same_output = False
        assert accepted == case['accept'], case['id']
        if case['sameOutput']:
            assert same_output, case['id']
        if probe:
            raw_path = Path(temp) / 'raw.bin'
            raw_path.write_bytes(raw)
            run = subprocess.run([probe, str(raw_path), str(info.compress_size),
                                  str(info.file_size), str(info.CRC)],
                                 capture_output=True, text=True, timeout=10, check=False)
            assert run.returncode == (0 if accepted else 1), (case['id'], run.stdout, run.stderr)
            print(f"{case['id']}: {run.stdout.strip()}")
        else:
            print(f"{case['id']}: {'accepted' if accepted else 'rejected'}; sameOutput={same_output}")
        passed += 1
print(f'{passed}/{len(fixtures)} corpus cases matched; Python zlib {zlib.ZLIB_RUNTIME_VERSION}')
