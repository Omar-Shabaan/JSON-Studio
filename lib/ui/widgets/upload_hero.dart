import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../state/converter_controller.dart';

const _sample = '''
{
  "pharmacy": "Al Shifa",
  "open": true,
  "products": [
    {"id": 1, "name": "Panadol", "price": 50, "tags": ["pain"]},
    {"id": 2, "name": "Brufen", "price": 62.5, "note": null, "tags": []}
  ]
}''';

class UploadHero extends StatelessWidget {
  const UploadHero({super.key, required this.controller});
  final ConverterController controller;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 620),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              const Icon(Icons.cloud_upload_outlined,
                  size: 56, color: AppColors.accent),
              const SizedBox(height: 16),
              const Text('Turn JSON into models',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Drop a .json file anywhere on this page.',
                  style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 24),
              Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                        onPressed: controller.pickFile,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload JSON file')),
                    OutlinedButton(
                        onPressed: () => controller.load(_sample),
                        child: const Text('Try a sample')),
                    TextButton(
                        onPressed: controller.startBlank,
                        child: const Text('Paste text')),
                  ]),
            ]),
          ),
        ),
      );
}
