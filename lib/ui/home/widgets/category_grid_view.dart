import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/home/state/home_bloc.dart';
import '/ui/home/state/home_event.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/category_list_tile.dart';
import '/ui/home/widgets/category_grid_header.dart';
import '/app/categories/domain/entities/category_entity.dart';

class CategoryGridView extends StatelessWidget {
  const CategoryGridView({super.key, required this.categories});
  final List<CategoryEntity> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CategoryGridHeader(),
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
              onTap: () {
                final homeBloc = context.read<HomeBloc>();
                homeBloc.add(SelectCategory(category.id));
              },
              onLongPress: () {
                final homeBloc = context.read<HomeBloc>();
                homeBloc.add(SelectCategory(category.id));
              },
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (_, state) => CategoryListTile(
                  category: category,
                  trailing: state is CategoryLoaded &&
                          state.categories.any((category) {
                            return category.isSelected;
                          })
                      ? Icon(
                          category.isSelected
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: Colors.black,
                        )
                      : null,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
