import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/config/aura_beh_config.dart';
import 'core/geography/geo_bounds.dart';
import 'modules/exploration/presentation/controllers/exploration_preview_controller.dart';
import 'modules/exploration/presentation/luum_exploration_preview.dart';
import 'modules/offline/data/models/offline_package_metadata.dart';
import 'modules/users/data/repositories/secure_session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final support = await getApplicationSupportDirectory();
    // Explicit pilot scope. No implicit discovery or switch of territory.
    const section = String.fromEnvironment('LUUM_SECTION_ID',
        defaultValue: '49b17231-4601-577b-9d27-94b4fee7b02b');
    final scope = OfflineCatalogScope(
      systemId: const String.fromEnvironment('LUUM_SYSTEM_ID',
          defaultValue: '03a083d9-aadc-594d-9153-484d0c52e109'),
      systemSlug: const String.fromEnvironment('LUUM_SYSTEM_SLUG',
          defaultValue: 'tren-maya'),
      sectionId: section == 'sistema' ? null : section,
    );
    const url = String.fromEnvironment('AURA_BEH_BASE_URL');
    AuraBehConfig? remote;
    if (url.isNotEmpty) {
      try {
        final config = AuraBehConfig.fromUrl(url);
        if (config.baseUri.scheme == 'https') remote = config;
      } on FormatException {
        // An invalid optional remote must not block local startup.
        debugPrint('Aura beh: configuración remota no válida.');
      }
    }
    const seed = String.fromEnvironment('LUUM_QA_IMPORT_NAME');
    Directory? qaSeed;
    if (kDebugMode && seed.isNotEmpty) {
      final match = RegExp(r'^qa-real-[a-z0-9_]+$').firstMatch(seed);
      if (match == null || match.end != seed.length) {
        throw const FormatException('Nombre de importación QA inválido.');
      }
      qaSeed = Directory.fromUri(support.uri.resolve('$seed/'));
    }
    runApp(await openLuumApp(
      support: support,
      scope: scope,
      bounds: GeoBounds(west: -94, south: 14, east: -85, north: 23),
      remoteConfig: remote,
      sessionStore: Platform.isAndroid && remote != null
          ? SecureSessionStore(remote.baseUri)
          : null,
      qaSeed: qaSeed,
    ));
  } catch (error) {
    debugPrint('Lúum: inicio local no disponible (${error.runtimeType}).');
    runApp(LuumExplorationPreview(
      synthetic: false,
      controller: ExplorationPreviewController(
        initialError: 'No se pudo abrir el almacenamiento local de Lúum.',
      ),
    ));
  }
}
