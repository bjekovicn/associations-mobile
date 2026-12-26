import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';

/// Recommends our other game in the paper style of the app: the whole card
/// opens it on Google Play, the cross closes the card for good.
class OtherGameCard extends StatelessWidget {
  const OtherGameCard({super.key, required this.onOpen, required this.onClose});

  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.primary.withValues(alpha: 0.7);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(width: 2, color: context.colors.primary),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: context.colors.paperGradientColors,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Assets.images.trainSwitcher
                          .image(width: 56, height: 56),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            // room for the cross
                            padding: const EdgeInsets.only(right: 24),
                            child: Text(
                              context.l10n.otherGameLabel,
                              style: context.textTheme.labelSmall!
                                  .copyWith(color: muted),
                            ),
                          ),
                          Text(
                            'Train Switcher',
                            style: context.textTheme.titleSmall!
                                .copyWith(color: context.colors.primary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.otherGameText,
                            style: context.textTheme.bodySmall!
                                .copyWith(color: context.colors.primary),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                context.l10n.otherGamePlay,
                                style: context.textTheme.labelLarge!
                                    .copyWith(color: context.colors.secondary),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: context.colors.secondary,
                              ),
                            ],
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
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close, color: muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
