import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/converter_controller.dart';
import 'widgets/input_panel.dart';
import 'widgets/output_panel.dart';
import 'widgets/upload_hero.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = ConverterController();
  final dragging = ValueNotifier(false);

  @override
  void dispose() {
    controller.dispose();
    dragging.dispose();
    super.dispose();
  }

  Widget _workspace() {
    final input = InputPanel(controller: controller);
    final output = OutputPanel(controller: controller);
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= 900) {
        return Row(children: [
          Expanded(flex: 2, child: input),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: output),
        ]);
      }
      return ListView(children: [
        SizedBox(height: 420, child: input),
        const SizedBox(height: 16),
        SizedBox(height: 560, child: output),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DropTarget(
          onDragEntered: (_) => dragging.value = true,
          onDragExited: (_) => dragging.value = false,
          onDragDone: (d) {
            dragging.value = false;
            if (d.files.isNotEmpty) controller.loadFile(d.files.first);
          },
          // Dragging repaints only the border, not the whole workspace.
          child: ValueListenableBuilder(
            valueListenable: dragging,
            builder: (context, active, child) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(
                    color: active ? AppColors.accent : Colors.transparent,
                    width: 3),
              ),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Row(children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('{', style: mono(color: AppColors.accent, size: 22)),
                      const SizedBox(width: 4),
                      Row(mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: Color(0xFF5CD0E3),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: Color(0xFF7DD3FC),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      Text('}', style: mono(color: const Color(0xFF7DD3FC), size: 22)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  const Text('JSON Studio',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 16),
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => Column(children: [
                      if (controller.busy) const LinearProgressIndicator(),
                      Expanded(
                        child: controller.started
                            ? _workspace()
                            : UploadHero(controller: controller),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}
