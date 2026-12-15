import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_button.dart';
import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/components/luum_text_field.dart';
import '../../domain/entities/itinerary_draft.dart';

typedef DraftFormSubmit = Future<void> Function(
  String name,
  String? startDate,
  String? endDate,
  List<DraftPlace> stops,
);

class LuumItineraryDraftForm extends StatefulWidget {
  const LuumItineraryDraftForm({
    super.key,
    this.draft,
    this.initialPlace,
    this.availablePlaces = const [],
    required this.busy,
    this.message,
    required this.onSubmit,
  });
  final ItineraryDraft? draft;
  final DraftPlace? initialPlace;
  final List<DraftPlace> availablePlaces;
  final bool busy;
  final String? message;
  final DraftFormSubmit onSubmit;
  @override
  State<LuumItineraryDraftForm> createState() => _LuumItineraryDraftFormState();
}

class _LuumItineraryDraftFormState extends State<LuumItineraryDraftForm> {
  late final _stops = _initialStops();

  List<DraftPlace> _initialStops() {
    final stops = <DraftPlace>[...?widget.draft?.stops];
    final place = widget.initialPlace;
    if (place != null &&
        stops.length < 100 &&
        !stops.any((stop) => stop.id == place.id)) {
      stops.add(place);
    }
    return stops;
  }

  bool _choosing = false;
  late final _name = TextEditingController(text: widget.draft?.name);
  late final _start = TextEditingController(text: widget.draft?.startDate);
  late final _end = TextEditingController(text: widget.draft?.endDate);
  String? _date(String value) => value.trim().isEmpty ? null : value.trim();
  @override
  void dispose() {
    _name.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    unawaited(
      widget.onSubmit(
        _name.text,
        _date(_start.text),
        _date(_end.text),
        List.unmodifiable(_stops),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LuumSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Datos de tu viaje',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LuumTextField(
          label: 'Nombre del itinerario',
          controller: _name,
          enabled: !widget.busy,
        ),
        const SizedBox(height: 12),
        LuumTextField(
          label: 'Fecha de inicio (AAAA-MM-DD)',
          controller: _start,
          enabled: !widget.busy,
          maxLength: 10,
        ),
        const SizedBox(height: 12),
        LuumTextField(
          label: 'Fecha de fin (AAAA-MM-DD)',
          controller: _end,
          enabled: !widget.busy,
          maxLength: 10,
        ),
        const SizedBox(height: 8),
        const Text(
          'Las fechas son opcionales. Las paradas no certifican rutas ni accesos.',
        ),
        const SizedBox(height: 12),
        Text('Paradas (${_stops.length})'),
        for (var i = 0; i < _stops.length; i++) ...[
          Text('${i + 1}. ${_stops[i].name}'),
          Wrap(
            spacing: 4,
            children: [
              LuumButton(
                'Subir',
                enabled: !widget.busy && i > 0,
                onPressed: () => setState(() {
                  final place = _stops.removeAt(i);
                  _stops.insert(i - 1, place);
                }),
              ),
              LuumButton(
                'Bajar',
                enabled: !widget.busy && i < _stops.length - 1,
                onPressed: () => setState(() {
                  final place = _stops.removeAt(i);
                  _stops.insert(i + 1, place);
                }),
              ),
              LuumButton(
                'Quitar',
                enabled: !widget.busy,
                onPressed: () => setState(() => _stops.removeAt(i)),
              ),
            ],
          ),
        ],
        LuumButton(
          _choosing ? 'Cerrar lugares' : 'Agregar lugar',
          enabled: !widget.busy && _stops.length < 100,
          onPressed: () => setState(() => _choosing = !_choosing),
        ),
        if (_choosing) ...[
          const Text('Lugares disponibles en la selección local actual'),
          if (widget.availablePlaces.isEmpty)
            const Text(
              'No hay lugares disponibles. Consulta el catálogo primero.',
            ),
          for (final place in widget.availablePlaces)
            LuumButton(
              place.name,
              enabled:
                  !widget.busy &&
                  _stops.length < 100 &&
                  !_stops.any((p) => p.id == place.id),
              onPressed: () => setState(() {
                _stops.add(place);
                _choosing = false;
              }),
            ),
        ],
        if (widget.message != null) Text(widget.message!),
        const SizedBox(height: 16),
        LuumButton(
          widget.busy ? 'Guardando…' : 'Guardar borrador',
          primary: true,
          enabled: !widget.busy,
          onPressed: _submit,
        ),
      ],
    ),
  );
}
