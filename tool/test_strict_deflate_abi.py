"""Standalone ABI checks, no third-party Python packages. Run from any directory."""
import argparse
import base64
import ctypes as c
import hashlib
import io
import json
from pathlib import Path
import struct
import zipfile
import zlib

parser = argparse.ArgumentParser()
parser.add_argument('library', type=Path)
parser.add_argument('--expected-version', default='1.4')
args = parser.parse_args()
lib = c.CDLL(str(args.library.resolve()))
u32, ptr = c.c_uint32, c.c_void_p
lib.luum_deflate_abi.restype = u32
lib.luum_deflate_version.restype = c.c_char_p
lib.luum_deflate_create.argtypes = [u32, u32]
lib.luum_deflate_create.restype = ptr
lib.luum_deflate_step.argtypes = [ptr, ptr, u32, ptr, u32, c.POINTER(u32), c.POINTER(u32)]
lib.luum_deflate_step.restype = c.c_int32
lib.luum_deflate_destroy.argtypes = [ptr]
lib.luum_deflate_destroy.restype = None
assert lib.luum_deflate_abi() == 1
version = lib.luum_deflate_version().decode()
assert version == args.expected_version, version
print(f'ABI 1; zlib {version}')

def step(ctx, data, cap):
    source = c.create_string_buffer(data) if data else None
    target = c.create_string_buffer(cap)
    used, made = u32(), u32()
    status = lib.luum_deflate_step(ctx, source, len(data), target, cap, c.byref(used), c.byref(made))
    assert used.value <= len(data) and made.value <= cap
    if status < 0:
        assert used.value == made.value == 0
    return status, used.value, target.raw[:made.value]

def decode(raw, size, chunk=4096, cap=8192):
    ctx = lib.luum_deflate_create(len(raw), size)
    assert ctx
    try:
        offset, output = 0, bytearray()
        # Every PROGRESS consumes or produces at least one byte.
        for _ in range(len(raw) + size + 2):
            status, used, block = step(ctx, raw[offset:offset+chunk], cap)
            offset += used
            output.extend(block)
            assert len(output) <= size
            if status < 0 or status == 1:
                assert step(ctx, b'', cap)[0] == -2
                return status, bytes(output), offset
            assert status == 0 and (used or block), (status, offset)
        raise AssertionError('No termination')
    finally:
        lib.luum_deflate_destroy(ctx)

fixtures = json.loads((Path(__file__).resolve().parent / 'fixtures/deflate_termination.json').read_text(encoding='utf-8'))
for case in fixtures:
    archive = base64.b64decode(case['zipBase64'], validate=True)
    assert hashlib.sha256(archive).hexdigest() == case['archiveSha256']
    with zipfile.ZipFile(io.BytesIO(archive)) as z:
        info = z.getinfo('catalog.json')
    offset = info.header_offset
    name, extra = struct.unpack_from('<HH', archive, offset+26)
    start = offset + 30 + name + extra
    raw = archive[start:start+info.compress_size]
    status, output, consumed = decode(raw, info.file_size)
    accepted = status == 1 and zlib.crc32(output) == info.CRC
    assert accepted == case['accept'], (case['id'], status)
    if status == 1:
        assert consumed == len(raw) and len(output) == info.file_size
    print(f"{case['id']}: {'accepted' if accepted else 'rejected'} ({status})")
print(f'{len(fixtures)}/{len(fixtures)} corpus cases')

# Explicit buffer and lifecycle checks independent of the corpus.
def compress(data):
    encoder = zlib.compressobj(wbits=-15)
    return encoder.compress(data) + encoder.flush()
for data, chunk, cap in [(b'', 1, 1), (b'a'*8192, 4096, 8192),
                         (b'a'*8193, 1, 17), (bytes(range(256))*16, 3, 31)]:
    raw = compress(data)
    assert decode(raw, len(data), chunk, cap) == (1, data, len(raw))
assert not lib.luum_deflate_create(0, 0)
assert not lib.luum_deflate_create(268435457, 0)
assert not lib.luum_deflate_create(1, 67108865)
ctx = lib.luum_deflate_create(3, 1)
try:
    assert step(ctx, b'', 8)[0] == 2
    assert step(ctx, b'1234', 8)[0] == -5
    assert step(ctx, b'', 8)[0] == -2
finally:
    lib.luum_deflate_destroy(ctx)
lib.luum_deflate_destroy(None)
for _ in range(100):
    ctx = lib.luum_deflate_create(2, 0)
    assert ctx
    lib.luum_deflate_destroy(ctx)
print('Additional boundary and lifecycle checks passed (including 100 create/destroy cycles).')
