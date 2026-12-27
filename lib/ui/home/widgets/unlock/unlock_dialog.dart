import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/app/unlocks/domain/unlocks_limits.dart';
import '/core/extensions/extensions.dart';
import '/ui/common/common_button.dart';
import '/ui/common/overlays/common_dialog.dart';
import '/ui/common/status/common_loading.dart';
import '/ui/home/state/unlock/unlock_cubit.dart';
import '/ui/home/state/unlock/unlock_state.dart';
import '/ui/home/widgets/category/category_list_tile.dart';

/// Offers to open [category] with a rewarded ad. Closes with `true` when it
/// was opened.
class UnlockDialog extends StatelessWidget {
  const UnlockDialog({super.key, required this.category});

  final CategoryEntity category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = UnlocksLimits.unlockDuration.inHours;
    return BlocConsumer<UnlockCubit, UnlockState>(
      listenWhen: (_, current) => current.status == UnlockStatus.unlocked,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) => CommonDialog(
        children: [
          SizedBox.square(
            dimension: 132,
            child: CategoryListTile(category: category, trailing: null),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.unlockText(hours),
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge!
                .copyWith(color: context.colors.primary),
          ),
          if (state.status == UnlockStatus.closedEarly ||
              state.status == UnlockStatus.unavailable) ...[
            const SizedBox(height: 12),
            Text(
              state.status == UnlockStatus.closedEarly
                  ? l10n.unlockClosedEarly
                  : l10n.unlockNoAd,
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall!
                  .copyWith(color: context.colors.errorBackground),
            ),
          ],
          const SizedBox(height: 20),
          if (state.status == UnlockStatus.loading)
            const SizedBox(height: 48, child: CommonLoading())
          else
            SizedBox(
              width: double.infinity,
              child: CommonButton(
                text: '▶\uFE0E ${l10n.unlockButton(hours)}',
                type: CommonButtonType.reward,
                onPressed: () => context.read<UnlockCubit>().watchAd(category),
              ),
            ),
        ],
      ),
    );
  }
}
