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
);

class LuumItineraryDraftForm extends StatefulWidget {
  const LuumItineraryDraftForm({
    super.key,
    this.draft,
    required this.busy,
    this.message,
    required this.onSubmit,
  });
  final ItineraryDraft? draft;
  final bool busy;
  final String? message;
  final DraftFormSubmit onSubmit;
  @override
  State<LuumItineraryDraftForm> createState() => _LuumItineraryDraftFormState();
}

class _LuumItineraryDraftFormState extends State<LuumItineraryDraftForm> {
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
      widget.onSubmit(_name.text, _date(_start.text), _date(_end.text)),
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
          'Las fechas son opcionales. Las paradas se incorporarán en el siguiente bloque.',
        ),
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
