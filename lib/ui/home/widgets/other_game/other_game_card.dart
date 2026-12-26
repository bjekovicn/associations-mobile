import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';
import '/ui/common/common_button.dart';

/// Recommends our other game: the whole card opens it on Google Play, the
/// cross closes the card for good.
class OtherGameCard extends StatelessWidget {
  const OtherGameCard({super.key, required this.onOpen, required this.onClose});

  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(width: 4, color: context.colors.primary),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Assets.images.trainSwitcher
                          .image(width: 88, height: 88),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            // room for the cross
                            padding: const EdgeInsets.only(right: 32),
                            child: Text(
                              context.l10n.otherGameLabel,
                              style: context.textTheme.labelMedium!
                                  .copyWith(color: context.colors.secondary),
                            ),
                          ),
                          Text(
                            'Train Switcher',
                            style: context.textTheme.titleMedium!
                                .copyWith(color: context.colors.primary),
                          ),
                          Text(
                            context.l10n.otherGameText,
                            style: context.textTheme.bodySmall!
                                .copyWith(color: context.colors.primary),
                          ),
                          const SizedBox(height: 8),
                          CommonButton(
                            text: context.l10n.otherGamePlay,
                            size: CommonButtonSize.small,
                            onPressed: onOpen,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  onPressed: onClose,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close, color: context.colors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
