import 'package:material_ui/material_ui.dart';

import '/app/unlocks/domain/unlocks_limits.dart';
import '/core/extensions/extensions.dart';

/// Says how locked categories are opened and for how long.
class LockedCategoriesInfo extends StatelessWidget {
  const LockedCategoriesInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.lock, size: 20, color: context.colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n
                .lockedCategoriesInfo(UnlocksLimits.unlockDuration.inHours),
            style: context.textTheme.titleSmall!
                .copyWith(color: context.colors.primary),
          ),
        ),
      ],
    );
  }
}
