import 'package:flutter/material.dart';

import '../models/app_mode.dart';
import '../state/kino_controller.dart';
import 'dialogs/appearance_dialog.dart';
import 'dialogs/engines_dialog.dart';
import 'dialogs/settings_dialog.dart';
import 'widgets/mux_workspace.dart';
import 'widgets/options_panel.dart';
import 'widgets/queue_workspace.dart';
import 'widgets/sidebar.dart';
import 'widgets/status_log_bar.dart';

class WorkbenchScreen extends StatelessWidget {
  const WorkbenchScreen({super.key, required this.controller});

  final KinoController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KinoSidebar(
                      controller: controller,
                      onOpenEngines: () => showDialog<void>(
                        context: context,
                        builder: (_) => EnginesDialog(controller: controller),
                      ),
                      onOpenAppearance: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            AppearanceDialog(controller: controller),
                      ),
                      onOpenSettings: () => showDialog<void>(
                        context: context,
                        builder: (_) => SettingsDialog(controller: controller),
                      ),
                    ),
                    Expanded(
                      child: controller.mode == AppMode.mux
                          ? MuxWorkspace(controller: controller)
                          : QueueWorkspace(controller: controller),
                    ),
                    OptionsPanel(controller: controller),
                  ],
                ),
              ),
              StatusLogBar(controller: controller),
            ],
          ),
        );
      },
    );
  }
}
