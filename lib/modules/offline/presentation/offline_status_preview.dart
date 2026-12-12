import 'dart:async';

import 'package:flutter/widgets.dart';

import 'components/luum_offline_status_panel.dart';
import 'controllers/offline_status_controller.dart';

/// Presentation binding. The composition root supplies the public loader.
class OfflineStatusPreview extends StatefulWidget {
  const OfflineStatusPreview({super.key, required this.load});
  final OfflineStatusLoader load;

  @override
  State<OfflineStatusPreview> createState() => _OfflineStatusPreviewState();
}

class _OfflineStatusPreviewState extends State<OfflineStatusPreview> {
  late final OfflineStatusController _controller = OfflineStatusController(
    () => widget.load(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, child) => LuumOfflineStatusPanel(
      busy: _controller.busy,
      checked: _controller.checked,
      status: _controller.status,
      error: _controller.error,
      onCheck: () => unawaited(_controller.check()),
    ),
  );
}
