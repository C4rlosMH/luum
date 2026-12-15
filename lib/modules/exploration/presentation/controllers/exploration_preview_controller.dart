import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/design/components/luum_navigation.dart';
import '../../../../core/geography/geo_bounds.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../../offline/data/local/active_catalog_reader.dart'
    show ActiveSnapshotChanged;
import '../../application/catalog_browse_repository.dart';
import '../../application/catalog_reload.dart';
import '../../application/catalog_media_locator.dart';
import '../../application/catalog_map_repository.dart';
import '../models/exploration_view_data.dart';
import '../map/luum_map_policy.dart';

/// Owns preview state and serializes the read requests. Screens never query.
/// A newer intent supersedes older responses; a stale snapshot requires reopening.
final class ExplorationPreviewController extends ChangeNotifier {
  ExplorationPreviewController({
    this._repository,
    this._mapRepository,
    this.reloader,
    CatalogMediaLocator? media,
    GeoBounds? initialBounds,
    CatalogHome? initialHome,
    CatalogViewport? initialViewport,
    String? initialError,
    String initialEditorialLanguage = 'es',
    String? initialLanguageNotice,
    this._saveEditorialLanguage,
  }) : _editorialLanguage = initialEditorialLanguage,
       _languageNotice = initialLanguageNotice,
       _media = media,
       _mapBounds = initialBounds,
       _home = initialHome == null
           ? null
           : HomeViewData.fromCatalog(initialHome, media: media),
       _viewport = initialViewport,
       _error = initialError;

  static const int pageSize = 50;
  CatalogBrowseRepository? _repository;
  final CatalogReloader? reloader;
  bool _reloading = false;
  bool get reloading => _reloading;
  bool get canReload => !_disposed && !_reloading && reloader != null;
  final CatalogMediaLocator? _media;
  HomeViewData? _home;
  CatalogViewport? _viewport;
  CatalogMapRepository? _mapRepository;
  CatalogMapRepository? get mapRepository => _mapRepository;
  GeoBounds? _mapBounds;
  String? _mapCategory, _mapMunicipality, _mapError;
  bool _mapLoading = false;
  LuumMapMode _mapMode = LuumMapPolicy.defaultMode;
  int _mapGeneration = 0;

  DetailViewData? _detail;
  String? _error;
  bool _dark = false;
  bool _loading = false;
  bool _disposed = false;
  bool _stale = false;
  LuumDestination _destination = LuumDestination.inicio;
  String _query = '';
  String? _category;
  String? _municipality;
  int _offset = 0;
  int _generation = 0;
  Timer? _debounce;
  Future<void> _tail = Future<void>.value();

  HomeViewData? get home => _home;
  CatalogViewport? get viewport => _viewport;
  DetailViewData? get detail => _detail;
  String? get error => _error;
  bool get dark => _dark;
  bool get loading => _loading;
  LuumDestination get destination => _destination;
  String get query => _query;
  String? get category => _category;
  String? get municipality => _municipality;
  int get offset => _offset;
  bool get canRead =>
      !_disposed && !_reloading && _repository != null && !_stale;
  bool get canReadMap =>
      !_disposed &&
      !_reloading &&
      !_stale &&
      mapRepository != null &&
      _mapBounds != null;
  bool get mapLoading => _mapLoading;
  LuumMapMode get mapMode => _mapMode;

  /// Retain explicit local mode and failure fallback across screen/filter reloads.
  void selectMapMode(LuumMapMode mode) {
    if (_disposed || _mapMode == mode) return;
    _mapMode = mode;
    notifyListeners();
  }

  String? get mapError => _mapError;
  String? get mapCategory => _mapCategory;
  String? get mapMunicipality => _mapMunicipality;

  void selectMapCategory(String? value) {
    if (!canReadMap) {
      return;
    }
    _mapCategory = value;
    refreshMap();
  }

  void selectMapMunicipality(String? value) {
    if (!canReadMap) {
      return;
    }
    _mapMunicipality = value;
    refreshMap();
  }

  /// Future map engines call this only for a settled camera window.
  void updateMapBounds(GeoBounds value) {
    if (_disposed || _reloading || _stale || mapRepository == null) {
      return;
    }
    _mapBounds = value;
    refreshMap();
  }

  void refreshMap() {
    if (!canReadMap) {
      return;
    }
    final generation = ++_mapGeneration;
    final bounds = _mapBounds!;
    final category = _mapCategory;
    final municipality = _mapMunicipality;
    _mapLoading = true;
    _mapError = null;
    _viewport = null;
    // Share the home/detail queue: the coordinator excludes simultaneous reads.
    _tail = _tail.then((_) async {
      if (_disposed || _stale || generation != _mapGeneration) {
        return;
      }
      try {
        final result = await mapRepository!.viewport(
          bounds,
          categoryId: category,
          municipalityId: municipality,
        );
        if (!_disposed && !_stale && generation == _mapGeneration) {
          _viewport = result;
        }
      } catch (error) {
        if (!_disposed && !_stale && generation == _mapGeneration) {
          if (error is ActiveSnapshotChanged) {
            _invalidateSnapshot();
          } else {
            _mapError = 'No se pudo consultar el territorio.';
          }
        }
      } finally {
        if (!_disposed && generation == _mapGeneration) {
          _mapLoading = false;
          notifyListeners();
        }
      }
    });
    notifyListeners();
  }

  void _invalidateSnapshot() {
    _stale = true;
    _generation++;
    _mapGeneration++;
    _debounce?.cancel();
    _home = null;
    _viewport = null;
    _detail = null;
    _loading = false;
    _detailPending = false;
    _mapLoading = false;
    _error = 'El catálogo cambió. Vuelve a abrir la vista.';
    _mapError = _error;
    notifyListeners();
  }

  /// Explicitly reopen the active snapshot. Never expose a partial reload.
  /// Discard old intents before waiting for the shared read queue.
  Future<void> reloadCatalog({Future<void> Function()? beforeReload}) {
    final reload = reloader;
    if (!canReload || reload == null) {
      return Future<void>.value();
    }
    _debounce?.cancel();
    _generation++;
    _mapGeneration++;
    _reloading = true;
    _stale = true;
    _loading = true;
    _mapLoading = true;
    _detailPending = false;
    _home = null;
    _viewport = null;
    _detail = null;
    _error = null;
    _mapError = null;
    _query = '';
    _category = null;
    _municipality = null;
    _mapCategory = null;
    _mapMunicipality = null;
    _offset = 0;
    final bounds = _mapBounds;
    _tail = _tail.then((_) async {
      if (_disposed) {
        return;
      }
      try {
        if (beforeReload != null) {
          await beforeReload();
        }
        if (_disposed) {
          return;
        }
        final result = await reload(bounds);
        if (_disposed) {
          return;
        }
        if (result == null) {
          _repository = null;
          _mapRepository = null;
          return;
        }
        final id = result.home.places.packageId;
        final map = result.viewport;
        if (result.home.categories.packageId != id ||
            result.home.municipalities.packageId != id ||
            (map != null &&
                (map.places.packageId != id ||
                    map.stations.packageId != id ||
                    map.section.packageId != id))) {
          throw StateError('Mixed catalog snapshots');
        }
        final home = HomeViewData.fromCatalog(result.home, media: _media);
        _repository = result.repository;
        _mapRepository = result.mapRepository;
        _home = home;
        _viewport = map;
        _stale = false;
      } catch (_) {
        if (!_disposed) {
          _error =
              'No se pudo recargar el catálogo. Comprueba el contenido local.';
          _mapError = _error;
        }
      } finally {
        if (!_disposed) {
          _reloading = false;
          _loading = false;
          _mapLoading = false;
          notifyListeners();
        }
      }
    });
    notifyListeners();
    return _tail;
  }

  bool get hasNext =>
      canRead && !_loading && _error == null && (_home?.hasNext ?? false);
  bool get isEditorial =>
      _query.trim().isEmpty &&
      _category == null &&
      _municipality == null &&
      _offset == 0;
  String get homeHeading => _query.trim().isNotEmpty
      ? 'Resultados de búsqueda'
      : isEditorial
      ? 'Descubre el territorio'
      : 'Lugares del territorio';
  bool get hasPrevious => canRead && !_loading && _offset > 0;
  String get territory {
    for (final m in _home?.municipalities ?? const <FilterOption>[]) {
      if (m.id == _municipality) {
        return m.label;
      }
    }
    return 'Todo el territorio';
  }

  /// After dispose, callers can await pending SQLite work before closing it.
  Future<void> get drained => _tail;

  final Future<void> Function(String)? _saveEditorialLanguage;
  String _editorialLanguage;
  String? _languageNotice;
  bool _languageBusy = false;
  String get editorialLanguage => _editorialLanguage;
  String? get languageNotice => _languageNotice;
  bool get languageBusy => _languageBusy;
  bool get hasEditorialLanguageSettings => _saveEditorialLanguage != null;

  Future<void> selectEditorialLanguage(String value) {
    final save = _saveEditorialLanguage;
    if (_disposed ||
        _languageBusy ||
        save == null ||
        (value != 'es' && value != 'en') ||
        (value == _editorialLanguage && _languageNotice == null)) {
      return Future<void>.value();
    }
    _languageBusy = true;
    _tail = _tail.then((_) async {
      try {
        if (_disposed) return;
        await save(value);
        if (_disposed) return;
        _editorialLanguage = value;
        _languageNotice = null;
        // Do not keep a detail loaded using the previous preference.
        // Home and map identities are unaffected.
        _detail = null;
      } catch (_) {
        if (!_disposed) {
          _languageNotice = 'No se pudo guardar el idioma. Intenta de nuevo.';
        }
      } finally {
        if (!_disposed) {
          _languageBusy = false;
          notifyListeners();
        }
      }
    });
    notifyListeners();
    return _tail;
  }

  void toggleTheme() {
    _dark = !_dark;
    notifyListeners();
  }

  void selectDestination(LuumDestination value) {
    _destination = value;
    _detail = null;
    // Preserve a pending home search when switching tabs. Cancel a detail intent.
    if (value != LuumDestination.inicio && _detailPending) {
      _generation++;
      _detailPending = false;
      _loading = false;
    }
    notifyListeners();
  }

  bool _detailPending = false;
  void back() {
    if (_reloading) {
      return;
    }
    _generation++;
    _debounce?.cancel();
    _detailPending = false;
    _detail = null;
    _loading = false;
    notifyListeners();
  }

  void search(String value) {
    if (!canRead) {
      return;
    }
    _query = value;
    _offset = 0;
    _refresh(debounce: true);
  }

  void selectCategory(String? value) {
    if (!canRead) {
      return;
    }
    _category = value;
    _offset = 0;
    _refresh();
  }

  /// Options are from the same active snapshot as the places being filtered.
  Map<String, String> get territoryOptions => Map.unmodifiable({
    for (final m in _home?.municipalities ?? const <FilterOption>[])
      m.id: m.label,
  });

  void selectAvailableMunicipality(String? value) {
    if (!canRead ||
        _home == null ||
        value == _municipality ||
        (value != null && !territoryOptions.containsKey(value))) {
      return;
    }
    selectMunicipality(value);
  }

  void selectMunicipality(String? value) {
    if (!canRead) {
      return;
    }
    _municipality = value;
    _offset = 0;
    _refresh();
  }

  void nextPage() {
    if (!hasNext || _offset > 2147483647 - pageSize) {
      return;
    }
    _offset += pageSize;
    _refresh();
  }

  void previousPage() {
    if (!hasPrevious) {
      return;
    }
    _offset -= pageSize;
    _refresh();
  }

  void retry() {
    if (canRead) {
      _refresh();
    }
  }

  void _refresh({bool debounce = false}) {
    _detail = null;
    _detailPending = false;
    final query = _query;
    final category = _category;
    final municipality = _municipality;
    final offset = _offset;
    _schedule(() async {
      final result = await _repository!.home(
        query: query,
        categoryId: category,
        municipalityId: municipality,
        limit: pageSize,
        offset: offset,
      );
      return () {
        _home = HomeViewData.fromCatalog(result, media: _media);
      };
    }, debounce: debounce);
  }

  /// Read only explicit POI/station associations from the pinned catalog.
  /// Share the existing catalog read queue; never infer a nearest station.
  Future<List<({String id, String name})>> itineraryStations(String poiId) {
    final repository = _repository;
    final result = Completer<List<({String id, String name})>>();
    _tail = _tail.then((_) async {
      try {
        if (!canRead ||
            repository == null ||
            !identical(repository, _repository)) {
          throw StateError('Catálogo no disponible.');
        }
        final detail = await repository.detail(poiId);
        if (!canRead || !identical(repository, _repository)) {
          throw StateError('El catálogo cambió.');
        }
        if (detail == null || detail.place.place.id != poiId) {
          result.complete(const []);
          return;
        }
        result.complete(
          List.unmodifiable([
            for (final distance in detail.distances.items)
              (id: distance.stationId, name: distance.stationName),
          ]),
        );
      } catch (error, stack) {
        if (!_disposed && error is ActiveSnapshotChanged) _invalidateSnapshot();
        result.completeError(error, stack);
      }
    });
    return result.future;
  }

  void openPlace(String id) {
    if (!canRead ||
        _loading ||
        _languageBusy ||
        _destination != LuumDestination.inicio) {
      return;
    }
    _detailPending = true;
    _schedule(() async {
      final detail = await _repository!.detail(id);
      return () {
        if (detail == null) {
          _error = 'La ficha ya no está disponible.';
        } else {
          _detail = DetailViewData.fromCatalog(detail, media: _media);
        }
      };
    });
  }

  void _schedule(
    Future<VoidCallback> Function() read, {
    bool debounce = false,
  }) {
    _debounce?.cancel();
    final generation = ++_generation;
    _loading = true;
    _error = null;
    notifyListeners();
    void enqueue() {
      _tail = _tail.then((_) async {
        if (_disposed || _stale || generation != _generation) {
          return;
        }
        try {
          final apply = await read();
          if (!_disposed && generation == _generation) {
            apply();
          }
        } catch (error) {
          if (!_disposed && generation == _generation) {
            if (error is ActiveSnapshotChanged) {
              _invalidateSnapshot();
            } else {
              _error = 'No se pudo consultar el catálogo.';
            }
          }
        } finally {
          if (!_disposed && generation == _generation) {
            _loading = false;
            _detailPending = false;
            notifyListeners();
          }
        }
      });
    }

    if (debounce) {
      _debounce = Timer(const Duration(milliseconds: 300), enqueue);
    } else {
      enqueue();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _mapGeneration++;
    _debounce?.cancel();
    super.dispose();
  }
}
