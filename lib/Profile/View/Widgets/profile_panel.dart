import 'package:flutter/material.dart';

class ProfilePanel extends StatelessWidget {
  final Widget child;

  const ProfilePanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: colors.shadow.withValues(alpha: 0.16),
      color: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
