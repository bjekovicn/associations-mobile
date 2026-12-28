import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/category/category_grid_header.dart';
import '/ui/home/widgets/category/category_list_tile.dart';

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
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (_, state) => CategoryListTile(
                  category: category,
                  trailing: state is CategoryLoaded && state.hasSelection
                      ? Icon(
                          state.isSelected(category.id)
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: context.colors.ink,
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
