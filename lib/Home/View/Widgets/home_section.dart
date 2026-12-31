import 'package:flutter/material.dart';

class HomeSection extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  final List<Widget> children;

  const HomeSection({
    super.key,
    required this.title,
    this.onViewAll,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (onViewAll != null)
              TextButton(onPressed: onViewAll, child: const Text("View all")),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          children[i],
        ],
      ],
    );
  }
}

/// A compact home card, using the same theme colors in light and dark mode.
class HomeSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;
  final bool error;

  const HomeSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.detail,
    this.actionLabel,
    this.onAction,
    this.loading = false,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Card(
      color: color.surfaceContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: error
                      ? color.errorContainer
                      : color.primaryContainer,
                  foregroundColor: error
                      ? color.onErrorContainer
                      : color.onPrimaryContainer,
                  child: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(icon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.bodyMedium),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: error ? color.error : color.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (detail != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          detail!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: color.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (actionLabel != null && onAction != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
