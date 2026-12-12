import 'dart:async';

import 'package:flutter/widgets.dart';

import 'components/luum_offline_publication_panel.dart';
import 'controllers/offline_publication_controller.dart';

/// Borrows the controller owned by the composition root. Navigation must not
/// dispose a public download or discard its result.
class OfflinePublicationPreview extends StatelessWidget {
  const OfflinePublicationPreview({
    super.key,
    required this.controller,
    this.synthetic = false,
    this.allowInstall = true,
  });

  final OfflinePublicationController controller;
  final bool synthetic, allowInstall;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, child) => LuumOfflinePublicationPanel(
      busy: controller.busy,
      value: controller.value,
      error: controller.error,
      synthetic: synthetic,
      onRefresh: () => unawaited(controller.refresh()),
      updateEnabled: controller.installOffer != null,
      installing: controller.installing,
      progress: controller.progress,
      notice: controller.notice,
      onInstall: allowInstall && controller.canInstall
          ? () => unawaited(controller.install())
          : null,
      onCancel: controller.canCancel ? controller.cancel : null,
    ),
  );
}
