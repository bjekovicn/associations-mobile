import 'package:associations/core/extensions/extensions.dart';
import 'package:associations/ui/home/widgets/styled_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/home/state/home_bloc.dart';
import '/ui/home/state/home_event.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/category_list_tile.dart';
import '/app/categories/domain/entities/category_entity.dart';

class CategoryGridView extends StatelessWidget {
  const CategoryGridView({super.key, required this.categories});
  final List<CategoryEntity> categories;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (_, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kategorije',
                    style: context.textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (state is CategoryLoaded &&
                      state.categories.any((e) => e.isSelected))
                    StyledButton(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(
                        'Obriši Sve',
                        style: context.textTheme.labelMedium!
                            .copyWith(color: Colors.white),
                      ),
                      onTap: () {
                        context.read<HomeBloc>().add(ClearSelectedCategories());
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: 8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: categories.length,
              itemBuilder: (_, index) {
                final category = categories[index];

                return GestureDetector(
                  onTap: () => context.read<HomeBloc>().add(
                        SelectCategory(category.id),
                      ),
                  onLongPress: () => context.read<HomeBloc>().add(
                        SelectCategory(category.id),
                      ),
                  child: CategoryListTile(
                    category: category,
                    trailing: state is CategoryLoaded &&
                            state.categories.any((e) => e.isSelected)
                        ? Icon(
                            category.isSelected
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: Colors.black,
                          )
                        : null,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
