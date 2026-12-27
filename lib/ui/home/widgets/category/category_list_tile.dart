import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/core/extensions/extensions.dart';
import '/ui/common/overlays/common_wrapper.dart';
import '/ui/home/widgets/category/category_lock_overlay.dart';
import '/ui/home/widgets/category/category_open_until.dart';

class CategoryListTile extends StatelessWidget {
  const CategoryListTile({
    super.key,
    required this.category,
    required this.trailing,
    this.locked = false,
    this.openUntil,
  });
  final CategoryEntity category;
  final Widget? trailing;
  final bool locked;

  /// When an unlocked category locks again.
  final DateTime? openUntil;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CommonWrapper(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              image: category.photo != null
                  ? DecorationImage(
                      image: AssetImage(category.photo!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: category.photo == null
                  ? context.colors.categoryPlaceholder
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    category.name,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyLarge!.copyWith(
                      color: category.photo == null
                          ? context.colors.accent
                          : context.colors.onImage,
                      shadows: [
                        Shadow(
                          blurRadius: 6.0,
                          color: context.colors.ink,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
        if (locked) const Positioned.fill(child: CategoryLockOverlay()),
        if (openUntil != null)
          Positioned(
            top: 10,
            left: 10,
            child: CategoryOpenUntil(until: openUntil!),
          ),
        // Positioned trailing widget
        if (trailing != null)
          Positioned(
            top: 8,
            right: 8,
            child: trailing!,
          ),
      ],
    );
  }
}
