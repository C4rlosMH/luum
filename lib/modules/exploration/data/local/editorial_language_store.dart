import 'dart:io';

/// Non-secret, device-local preference. Never changes an account or catalog.
final class EditorialLanguageStore {
  EditorialLanguageStore(Directory support)
    : _file = File.fromUri(support.uri.resolve('editorial-language-v1.txt'));

  final File _file;
  String _language = 'es';
  String get language => _language;
  String? notice;

  Future<void> restore() async {
    try {
      final type = await FileSystemEntity.type(_file.path, followLinks: false);
      if (type == FileSystemEntityType.notFound) return;
      if (type != FileSystemEntityType.file || await _file.length() != 2) {
        throw const FormatException('Preferencia inválida.');
      }
      final value = await _file.readAsString();
      if (value != 'es' && value != 'en') {
        throw const FormatException('Idioma inválido.');
      }
      _language = value;
    } catch (_) {
      notice = 'No se pudo leer el idioma guardado. Se usa español.';
    }
  }

  /// The composition controller serializes calls. Write a complete temporary
  /// file beside the destination before replacing the old preference.
  Future<void> save(String value) async {
    if (value != 'es' && value != 'en') {
      throw ArgumentError('Idioma no admitido.');
    }
    final type = await FileSystemEntity.type(_file.path, followLinks: false);
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.file) {
      throw const FileSystemException('Destino de preferencia inválido.');
    }
    final temporary = await _file.parent.createTemp('.editorial-language-');
    try {
      final pending = File.fromUri(temporary.uri.resolve('language.txt'));
      await pending.writeAsString(value, flush: true);
      await pending.rename(_file.path);
      _language = value;
      notice = null;
    } finally {
      try {
        await temporary.delete(recursive: true);
      } on FileSystemException {
        // Cleanup failure does not change the committed preference.
      }
    }
  }
}
