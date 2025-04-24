import 'package:associations/ui/home/widgets/styled_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '/core/extensions/extensions.dart';
import '/app/categories/domain/entities/category_entity.dart';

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
        StyledButton(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              image: category.photo != null
                  ? DecorationImage(
                      image: CachedNetworkImageProvider(category.photo!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: category.photo == null ? Colors.purple.shade200 : null,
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
                      color:
                          category.photo == null ? Colors.amber : Colors.white,
                      fontWeight: FontWeight.w500,
                      shadows: [
                        Shadow(
                          blurRadius: 6.0,
                          color: Colors.black,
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
