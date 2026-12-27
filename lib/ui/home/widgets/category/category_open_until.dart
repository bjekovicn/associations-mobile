import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';

/// Until what time an unlocked category stays open.
class CategoryOpenUntil extends StatelessWidget {
  const CategoryOpenUntil({super.key, required this.until});

  final DateTime until;

  @override
  Widget build(BuildContext context) {
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(until),
      alwaysUse24HourFormat: true,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.colors.accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.l10n.openUntil(time),
        style: context.textTheme.labelMedium!
            .copyWith(color: context.colors.primary),
      ),
    );
  }
}
