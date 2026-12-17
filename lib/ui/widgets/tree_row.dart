import 'package:flutter/material.dart';

import '../../core/theme.dart';

class TreeRow extends StatefulWidget {
  const TreeRow({
    super.key,
    required this.name,
    required this.value,
    required this.depth,
    required this.expanded,
    required this.selected,
    required this.onTap,
    required this.onCopy,
  });
  final String name;
  final Object? value;
  final int depth;
  final bool expanded, selected;
  final VoidCallback onTap, onCopy;

  @override
  State<TreeRow> createState() => _TreeRowState();
}

class _TreeRowState extends State<TreeRow> {
  bool hover = false;

  String _count(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

  String _short(String s) {
    final line = s.replaceAll('\n', r'\n');
    return line.length <= 80 ? '"$line"' : '"${line.substring(0, 80)}…"';
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final branch = v is Map || v is List;
    final (type, text, color) = switch (v) {
      Map() => (
          'object',
          widget.expanded ? '{ ${_count(v.length, 'key')} }' : '{ … }',
          AppColors.object
        ),
      List() => (
          'array',
          widget.expanded ? '[ ${_count(v.length, 'item')} ]' : '[ … ]',
          AppColors.array
        ),
      String() => ('string', _short(v), AppColors.string),
      num() => ('number', '$v', AppColors.number),
      bool() => ('bool', '$v', AppColors.boolean),
      _ => ('null', 'null', AppColors.muted),
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: EdgeInsets.only(left: 6 + widget.depth * 18.0, right: 4),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppColors.accent.withOpacity(0.14)
                : hover
                    ? AppColors.accent.withOpacity(0.07)
                    : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(children: [
            SizedBox(
              width: 24,
              child: branch
                  ? AnimatedRotation(
                      turns: widget.expanded ? 0 : -0.25,
                      duration: const Duration(milliseconds: 150),
                      child: const Icon(Icons.expand_more_rounded,
                          size: 20, color: AppColors.muted),
                    )
                  : null,
            ),
            Text(widget.name,
                style: mono(color: AppColors.text, size: 13.5)
                    .copyWith(fontWeight: FontWeight.w700)),
            Text(' : ', style: mono(color: AppColors.muted)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: color.withOpacity(0.35)),
              ),
              child: Text(type,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: mono(color: branch ? AppColors.muted : color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            if (hover || widget.selected)
              IconButton(
                  tooltip: 'Copy value',
                  iconSize: 16,
                  onPressed: widget.onCopy,
                  icon: const Icon(Icons.copy_rounded)),
          ]),
        ),
      ),
    );
  }
}
