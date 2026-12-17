import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../generator/model_generator.dart';
import '../../services/download.dart';
import '../../state/converter_controller.dart';

class CodeView extends StatelessWidget {
  const CodeView({super.key, required this.controller});
  final ConverterController controller;

  static final _token = RegExp(
      r'''(//[^\n]*|^\s*#[^\n]*)|('(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*")|\b(class|final|factory|required|return|as|null|static|void|this|public|export|const|new|import|from|def|if|else|is|for|in|None|self|cls)\b|(@\w+|\b(?:[A-Z]\w*|int|long|double|bool|boolean|dynamic)\b)''');

  TextSpan _highlight(String code) {
    const colors = [
      AppColors.muted,
      AppColors.string,
      AppColors.key,
      AppColors.accent,
    ];
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _token.allMatches(code)) {
      final group = [1, 2, 3, 4].firstWhere((i) => m[i] != null);
      spans.add(TextSpan(text: code.substring(last, m.start)));
      spans.add(
          TextSpan(text: m[0], style: TextStyle(color: colors[group - 1])));
      last = m.end;
    }
    spans.add(TextSpan(text: code.substring(last)));
    return TextSpan(children: spans, style: mono());
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: controller.code));
    messenger.showSnackBar(
        SnackBar(content: Text('${controller.language.label} code copied')));
  }

  /// Dart file names are snake_case.
  String get _fileName {
    final language = controller.language;
    if (language == Language.java) {
      final match = RegExp(r'^public class (\w+)', multiLine: true)
          .firstMatch(controller.code);
      return '${match?[1] ?? 'Root'}.java';
    }
    final name = controller.rootName
        .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
        .toLowerCase();
    return '${name.isEmpty ? 'models' : name}.${language.extension}';
  }

  Widget _languageTab(BuildContext context, Language language) {
    final selected = controller.language == language;
    const duration = Duration(milliseconds: 180);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.selectLanguage(language),
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(selected ? 1 : 0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedDefaultTextStyle(
              duration: duration,
              style: DefaultTextStyle.of(context).style.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.background : AppColors.muted,
                  ),
              child: Text(language.label),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lines = controller.code.split('\n');
    return Column(children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            for (final language in Language.values)
              Expanded(child: _languageTab(context, language)),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
            child: TextFormField(
              initialValue: controller.rootName,
              onChanged: controller.rename,
              decoration:
                  InputDecoration(
                  labelText: 'Root class name',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.accent),
                  ),
                ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: controller.code.isEmpty ? null : () => _copy(context),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: controller.code.isEmpty
                ? null
                : () => downloadText(_fileName, controller.code),
            icon: const Icon(Icons.download, size: 18),
            label: Text('Export .${controller.language.extension}'),
          ),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            // Only the visible lines are highlighted and laid out.
            child: TweenAnimationBuilder<double>(
              key: ValueKey(controller.language),
              tween: Tween(begin: 0.3, end: 1),
              duration: const Duration(milliseconds: 180),
              builder: (_, opacity, child) =>
                  Opacity(opacity: opacity, child: child),
              child: SelectionArea(
                child: ListView.builder(
                  itemCount: lines.length,
                  itemBuilder: (_, i) => Text.rich(_highlight(lines[i])),
                ),
              ),
            ),
          ),
        ),
      ]);
  }
}
