import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/design/components/luum_button.dart';

import 'components/luum_itinerary_list.dart';
import 'controllers/itinerary_list_controller.dart';
import 'controllers/itinerary_detail_controller.dart';
import 'screens/itinerary_detail_screen.dart';
import 'screens/itinerary_draft_screen.dart';
import 'components/luum_itinerary_drafts.dart';
import '../domain/entities/itinerary_draft.dart';

/// Account-keyed binding; disposed on logout, account change or leaving the view.
class ItineraryAccountPreview extends StatefulWidget {
  const ItineraryAccountPreview({
    super.key,
    required this.loader,
    this.detailLoader,
    this.draftLoader,
    this.draftSaver,
    this.availablePlaces = const [],
    this.initialPlace,
    this.onConsumeInitialPlace,
  });
  final List<DraftPlace> availablePlaces;
  final DraftPlace? initialPlace;
  final VoidCallback? onConsumeInitialPlace;
  final ItineraryDraftLoader? draftLoader;
  final ItineraryDraftSaver? draftSaver;
  final ItineraryLoader loader;
  final ItineraryDetailLoader? detailLoader;
  @override
  State<ItineraryAccountPreview> createState() =>
      _ItineraryAccountPreviewState();
}

class _ItineraryAccountPreviewState extends State<ItineraryAccountPreview> {
  late final ItineraryListController _controller;
  ItineraryDetailController? _detail;
  bool _editing = false;
  ItineraryDraft? _draft;
  DraftPlace? _editorPlace;

  void _edit(ItineraryDraft? draft) {
    if (_controller.busy) {
      return;
    }
    final place = widget.initialPlace;
    if (place != null && draft != null && draft.stops.length >= 100 &&
        !draft.stops.any((stop) => stop.id == place.id)) {
      setState(() => _controller.draftMessage =
          'Este itinerario ya tiene 100 paradas. Elige otro o cancela la selección.');
      return;
    }
    setState(() {
      _editing = true;
      _draft = draft;
      _editorPlace = place;
      _controller.clearDraftMessage();
    });
    if (place != null) widget.onConsumeInitialPlace?.call();
  }

  void _closeEditor() {
    if (_controller.busy) {
      return;
    }
    setState(() {
      _editing = false;
      _draft = null;
      _editorPlace = null;
      _controller.clearDraftMessage();
    });
  }

  Future<void> _save(String name, String? startDate, String? endDate, List<DraftPlace> stops) async {
    final saved = await _controller.saveDraft(
      _draft?.id,
      name: name,
      startDate: startDate,
      endDate: endDate,
      stops: stops,
    );
    if (mounted && saved) {
      _closeEditor();
    }
  }

  void _open(String id) {
    final loader = widget.detailLoader;
    if (loader == null || _controller.busy || _detail != null) {
      return;
    }
    final detail = ItineraryDetailController(loader, id);
    setState(() => _detail = detail);
    unawaited(detail.load());
  }

  void _back() {
    final detail = _detail;
    setState(() => _detail = null);
    detail?.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller = ItineraryListController(
      ({required bool refresh}) => widget.loader(refresh: refresh),
      loadDrafts: widget.draftLoader,
      saveDraft: widget.draftSaver,
    );
    unawaited(_controller.load(refresh: false));
  }

  @override
  void dispose() {
    _detail?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    if (detail != null) {
      return ItineraryDetailScreen(controller: detail, onBack: _back);
    }
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        if (_editing) {
          return ItineraryDraftScreen(
            draft: _draft,
            initialPlace: _editorPlace,
            busy: _controller.busy,
            message: _controller.draftMessage,
            onBack: _closeEditor,
            onSubmit: _save,
            availablePlaces: widget.availablePlaces,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_controller.canEdit && widget.initialPlace != null) ...[
              Text('Agregar ${widget.initialPlace!.name} a un itinerario. Elige uno o crea un borrador.'),
              LuumButton('Cancelar selección', enabled: !_controller.busy,
                onPressed: () {
                  _controller.clearDraftMessage();
                  widget.onConsumeInitialPlace?.call();
                }),
              const SizedBox(height: 12),
            ],
            if (_controller.canEdit)
              LuumItineraryDrafts(
                drafts: _controller.drafts,
                busy: _controller.busy,
                message: _controller.draftMessage,
                onCreate: () => _edit(null),
                onEdit: _edit,
              ),
            LuumItineraryList(
              controller: _controller,
              onOpen: widget.detailLoader == null ? null : _open,
            ),
          ],
        );
      },
    );
  }
}
