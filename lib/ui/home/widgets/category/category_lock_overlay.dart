import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';

/// Darkens a locked category and puts a padlock on it.
class CategoryLockOverlay extends StatelessWidget {
  const CategoryLockOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: const Alignment(0, -0.3),
      decoration: BoxDecoration(
        color: context.colors.lockOverlay,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.lock,
        size: 48,
        color: context.colors.accent,
        semanticLabel: context.l10n.locked,
      ),
    );
  }
}
