import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';
import '/ui/common/overlays/common_wrapper.dart';

/// Recommends our other game in one low row, framed like the play button: the
/// whole card opens it on Google Play, the cross closes the card for good.
class OtherGameCard extends StatelessWidget {
  const OtherGameCard({super.key, required this.onOpen, required this.onClose});

  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onImage.withValues(alpha: 0.8);
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(16),
      child: CommonWrapper(
        padding: const EdgeInsets.only(left: 6),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Assets.images.trainSwitcher.image(width: 36, height: 36),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.otherGameLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        context.textTheme.labelSmall!.copyWith(color: muted),
                  ),
                  Text(
                    'Train Switcher',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall!
                        .copyWith(color: context.colors.onPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: context.colors.accent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                context.l10n.otherGamePlay,
                style: context.textTheme.labelLarge!
                    .copyWith(color: context.colors.primary),
              ),
            ),
            IconButton(
              onPressed: onClose,
              iconSize: 18,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: Icon(Icons.close, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
