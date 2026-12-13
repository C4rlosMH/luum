"""Configure Android backup protection without rewriting the manifest."""
import re
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
manifest = ROOT / 'android/app/src/main/AndroidManifest.xml'
xml_root = manifest.parent / 'res/xml'
attrs = {
    'allowBackup': 'false',
    'fullBackupContent': '@xml/luum_session_backup_rules',
    'dataExtractionRules': '@xml/luum_session_extraction_rules',
}
for value in attrs.values():
    if value.startswith('@xml/'):
        ET.parse(xml_root / (value.split('/')[-1] + '.xml'))
raw = manifest.read_bytes()
ET.fromstring(raw)
match = re.search(rb'<application(?=\s|>)\s*[^>]*>', raw)
if match is None:
    raise SystemExit('No se encontro la etiqueta application')
tag = match.group()
original = tag
nl = b'\r\n' if b'\r\n' in raw else b'\n'
for name, value in attrs.items():
    attribute = ('android:' + name).encode('ascii')
    existing = re.search(rb'(?<![\w:])' + attribute + rb'\s*=\s*(["\'])(.*?)\1', tag)
    encoded = value.encode('ascii')
    if existing:
        if existing.group(2) != encoded:
            raise SystemExit('Atributo existente incompatible: ' + name)
    else:
        tag = tag.replace(b'<application', b'<application' + nl + b'        ' + attribute + b'="' + encoded + b'"', 1)
updated = raw[:match.start()] + tag + raw[match.end():]
ET.fromstring(updated)
if updated != raw:
    manifest.write_bytes(updated)
print('PROTECCION DE BACKUP ANDROID CONFIGURADA')
