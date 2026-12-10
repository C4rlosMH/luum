"""Import a pinned upstream zlib source subset, without building or downloading."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import stat
import tempfile
import zipfile

VERSION = "1.4"
URL = "https://www.zlib.net/zlib14.zip"
EXPECTED_SHA256 = "38bc7ed1c8ac3c870a159623deacf74a46c393ae1ad23f1dca1ed8e272deb058"
FILES = (
    "LICENSE", "README", "ChangeLog",
    "adler32.c", "crc32.c", "inflate.c", "inffast.c", "inftrees.c", "zutil.c",
    "zlib.h", "zconf.h", "zutil.h", "crc32.h", "inflate.h", "inffast.h",
    "inffixed.h", "inftrees.h", "gzguts.h",
)
ATTRIBUTES = b"# Preserve upstream bytes (including line endings).\n* -text\n"
DESTINATION = Path("packages/luum_strict_deflate/src/third_party/zlib")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def collect(archive):
    # The trusted release archive is small; hash and parse the same bytes.
    import io
    with archive.open("rb") as source:
        data = source.read(4 * 1024 * 1024 + 1)
    if len(data) > 4 * 1024 * 1024 or sha(data) != EXPECTED_SHA256:
        raise ValueError("SHA-256 del ZIP oficial incorrecto")
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        entries = z.infolist()
        roots = [i.filename for i in entries if not i.is_dir() and
                 PurePosixPath(i.filename).name == "zlib.h" and
                 len(PurePosixPath(i.filename).parts) <= 2]
        if len(roots) != 1:
            raise ValueError("No se identificó una raíz upstream única")
        prefix = roots[0][:-len("zlib.h")]
        if prefix not in ("", "zlib-1.4/"):
            raise ValueError("Raíz upstream inesperada: " + prefix)
        result = {}
        for name in FILES:
            candidates = [i for i in entries if i.filename == prefix + name]
            if len(candidates) != 1:
                raise ValueError("Archivo ausente o duplicado: " + name)
            info = candidates[0]
            mode = stat.S_IFMT(info.external_attr >> 16)
            if info.is_dir() or mode not in (0, stat.S_IFREG) or info.flag_bits & 1:
                raise ValueError("Entrada no regular: " + name)
            if not 0 < info.file_size <= 4 * 1024 * 1024:
                raise ValueError("Tamaño inesperado: " + name)
            result[name] = z.read(info)
    if not re.search(rb'^\s*#\s*define\s+ZLIB_VERSION\s+"1\.4"\s*$',
                     result["zlib.h"], re.MULTILINE):
        raise ValueError("ZLIB_VERSION no corresponde a 1.4")
    license_text = result["LICENSE"].lower()
    if not all(word in license_text for word in (b"gailly", b"adler", b"permission")):
        raise ValueError("Aviso de licencia inesperado")
    manifest = {"version": VERSION, "url": URL, "archiveSha256": EXPECTED_SHA256,
                "files": [{"path": n, "bytes": len(result[n]), "sha256": sha(result[n])}
                          for n in sorted(result)]}
    result["UPSTREAM.json"] = (json.dumps(manifest, indent=2) + "\n").encode("utf-8")
    result[".gitattributes"] = ATTRIBUTES
    return result


def verify(destination, expected):
    if not destination.is_dir() or destination.is_symlink():
        raise ValueError("Directorio de fuentes ausente o no regular")
    actual = {p.name for p in destination.iterdir()}
    if actual != set(expected):
        raise ValueError("Inventario local distinto del inventario autorizado")
    for name, data in expected.items():
        p = destination / name
        if p.is_symlink() or not p.is_file() or p.read_bytes() != data:
            raise ValueError("Contenido local distinto: " + name)


def install(destination, expected):
    if destination.exists() or destination.is_symlink():
        verify(destination, expected)
        return
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="zlib-import-", dir=destination.parent) as tmp:
        staged = Path(tmp) / "verified"
        staged.mkdir()
        for name, data in expected.items():
            (staged / name).write_bytes(data)
        verify(staged, expected)
        if destination.exists() or destination.is_symlink():
            raise ValueError("El destino apareció durante la importación")
        staged.rename(destination)
    verify(destination, expected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", required=True, type=Path)
    parser.add_argument("--verify", action="store_true", help="No escribir archivos")
    args = parser.parse_args()
    repo = Path(__file__).resolve().parent.parent
    if not (repo / "pubspec.yaml").is_file() or not (repo / ".git").exists():
        parser.exit(1, "Ejecutar desde una copia del repositorio Lúum.\n")
    try:
        expected = collect(args.archive)
        destination = repo / DESTINATION
        if args.verify:
            verify(destination, expected)
        else:
            install(destination, expected)
    except (OSError, ValueError, zipfile.BadZipFile, RuntimeError) as exc:
        parser.exit(1, f"ERROR: {exc}\n")
    print(f"zlib {VERSION}: SHA-256 del ZIP correcto")
    print(f"{len(FILES)} archivos upstream verificados byte a byte")
    print(f"Licencia conservada: {destination / 'LICENSE'}")
    print(f"Inventario: {destination / 'UPSTREAM.json'}")
    print("Sin compilación ni cambios en el auditor.")


if __name__ == "__main__":
    main()
