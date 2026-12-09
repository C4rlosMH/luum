import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Configuración compartida de las conexiones SQLite.
DatabaseSetup _databaseSetup() {
  return (database) {
    database.execute('PRAGMA foreign_keys = ON');
  };
}

/// Centraliza la apertura y configuración de bases de datos SQLite.
abstract final class SqliteConnection {
  /// Abre una base de datos persistente en un isolate dedicado.
  static QueryExecutor openFile(File file) {
    return NativeDatabase.createInBackground(
      file,
      setup: _databaseSetup(),
      readPool: 0,
    );
  }

  /// Abre una base de datos temporal en memoria.
  ///
  /// Utilizada principalmente para pruebas automatizadas.
  static QueryExecutor openMemory() {
    return NativeDatabase.memory(setup: _databaseSetup());
  }
}
