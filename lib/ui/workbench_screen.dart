import 'package:flutter/material.dart';

import '../models/app_mode.dart';
import '../state/kino_controller.dart';
import 'dialogs/settings_modal.dart';
import 'widgets/mux_workspace.dart';
import 'widgets/options_panel.dart';
import 'widgets/queue_workspace.dart';
import 'widgets/sidebar.dart';
import 'widgets/status_log_bar.dart';
import 'widgets/window_titlebar.dart';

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
              WindowTitleBar(controller: controller),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KinoSidebar(
                      controller: controller,
                      onOpenEngines: () => SettingsModal.show(
                        context,
                        controller: controller,
                        initialPage: SettingsPage.engines,
                      ),
                      onOpenAppearance: () => SettingsModal.show(
                        context,
                        controller: controller,
                        initialPage: SettingsPage.appearance,
                      ),
                      onOpenSettings: () => SettingsModal.show(
                        context,
                        controller: controller,
                        initialPage: SettingsPage.main,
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
