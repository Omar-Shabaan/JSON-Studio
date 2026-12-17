import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../state/converter_controller.dart';
import 'panel.dart';

class InputPanel extends StatelessWidget {
  const InputPanel({super.key, required this.controller});
  final ConverterController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Panel(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => Column(children: [
            Row(children: [
              FilledButton.icon(
                  onPressed: c.pickFile,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload JSON')),
              const Spacer(),
              TextButton(onPressed: c.format, child: const Text('Format')),
              TextButton(
                  onPressed: () => c.load(''), child: const Text('Clear')),
            ]),
            if (c.fileName != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(c.fileName!),
                subtitle:
                    Text('${(c.sizeInBytes / 1024).toStringAsFixed(1)} KB'),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: c.isLarge
                  ? const Center(
                      child: Text('Large file loaded. Preview it in the tree.'))
                  : TextField(
                      controller: c.input,
                      onChanged: c.edit,
                      expands: true,
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.top,
                      style: mono(),
                      decoration: const InputDecoration(
                        hintText: 'Drop a .json file here, or paste JSON',
                      ),
                    ),
            ),
            if (c.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(c.error!,
                    style: const TextStyle(color: AppColors.error)),
              ),
          ]),
        ),
    );
  }
}
