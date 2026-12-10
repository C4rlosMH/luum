import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/design/components/luum_navigation.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';
import '../../../offline/data/local/active_catalog_reader.dart'
    show ActiveSnapshotChanged;
import '../../application/catalog_browse_repository.dart';
import '../models/exploration_view_data.dart';

/// Owns preview state and serializes the read requests. Screens never query.
/// A newer intent supersedes older responses; a stale snapshot requires reopening.
final class ExplorationPreviewController extends ChangeNotifier {
  ExplorationPreviewController({
    this._repository,
    CatalogHome? initialHome,
    CatalogViewport? initialViewport,
    String? initialError,
  }) : _home = initialHome == null
           ? null
           : HomeViewData.fromCatalog(initialHome),
       _viewport = initialViewport,
       _error = initialError;

  static const int pageSize = 50;
  final CatalogBrowseRepository? _repository;
  HomeViewData? _home;
  CatalogViewport? _viewport;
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
  bool get canRead => _repository != null && !_stale;
  bool get hasNext =>
      canRead &&
      !_loading &&
      _error == null &&
      _home?.places.length == pageSize;
  bool get hasPrevious => canRead && !_loading && _offset > 0;
  String get territory {
    for (final m in _home?.municipalities ?? const <FilterOption>[]) {
      if (m.id == _municipality) {
        return m.label;
      }
    }
    return 'Territorio de prueba';
  }

  /// After dispose, callers can await pending SQLite work before closing it.
  Future<void> get drained => _tail;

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
        _home = HomeViewData.fromCatalog(result);
      };
    }, debounce: debounce);
  }

  void openPlace(String id) {
    if (!canRead || _loading || _destination != LuumDestination.inicio) {
      return;
    }
    _detailPending = true;
    _schedule(() async {
      final detail = await _repository!.detail(id);
      return () {
        if (detail == null) {
          _error = 'La ficha ya no está disponible.';
        } else {
          _detail = DetailViewData.fromCatalog(detail);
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
        if (_disposed || generation != _generation) {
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
              _stale = true;
              _home = null;
              _viewport = null;
              _detail = null;
              _error = 'El catálogo cambió. Vuelve a abrir la vista.';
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
    _debounce?.cancel();
    super.dispose();
  }
}
