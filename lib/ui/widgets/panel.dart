import 'package:flutter/material.dart';

import '../../core/theme.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.highlighted = false});
  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
              color: highlighted ? AppColors.accent : AppColors.border,
              width: highlighted ? 2 : 1),
        ),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      );
}
