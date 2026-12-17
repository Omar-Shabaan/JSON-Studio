import 'package:flutter/material.dart';

import '../../state/converter_controller.dart';
import 'code_view.dart';
import 'json_tree.dart';
import 'panel.dart';

class OutputPanel extends StatelessWidget {
  const OutputPanel({super.key, required this.controller});
  final ConverterController controller;

  @override
  Widget build(BuildContext context) => Panel(
        child: DefaultTabController(
          length: 2,
          child: Column(children: [
            const TabBar(tabs: [Tab(text: 'Tree'), Tab(text: 'Models')]),
            const SizedBox(height: 12),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => TabBarView(children: [
                  controller.hasData
                      ? JsonTree(data: controller.data)
                      : const Center(
                          child: Text('Upload a JSON file to see its tree.')),
                  CodeView(controller: controller),
                ]),
              ),
            ),
          ]),
        ),
      );
}
