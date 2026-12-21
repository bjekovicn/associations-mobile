import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/widgets/overlays/common_wrapper.dart';

class CategoryListTile extends StatelessWidget {
  const CategoryListTile({
    super.key,
    required this.category,
    required this.trailing,
  });
  final CategoryEntity category;
  final Widget? trailing;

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
