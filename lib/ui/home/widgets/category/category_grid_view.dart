import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/state/unlock/unlock_cubit.dart';
import '/ui/home/widgets/category/category_grid_header.dart';
import '/ui/home/widgets/category/category_list_tile.dart';
import '/ui/home/widgets/category/locked_categories_info.dart';
import '/ui/home/widgets/unlock/unlock_dialog.dart';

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
        BlocBuilder<HomeBloc, HomeState>(
          builder: (_, state) => state is CategoryLoaded && state.hasLocks
              ? const LockedCategoriesInfo()
              : const SizedBox.shrink(),
        ),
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

            return BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                final loaded = state is CategoryLoaded ? state : null;
                final locked = loaded?.isLocked(category.id) ?? false;
                return GestureDetector(
                  onTap: () => locked
                      ? _offerUnlock(context, category)
                      : context
                          .read<HomeBloc>()
                          .add(SelectCategory(category.id)),
                  child: CategoryListTile(
                    category: category,
                    locked: locked,
                    openUntil: loaded?.openUntil[category.id],
                    trailing: loaded != null && loaded.hasSelection && !locked
                        ? Icon(
                            loaded.isSelected(category.id)
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: context.colors.ink,
                          )
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _offerUnlock(
    BuildContext context,
    CategoryEntity category,
  ) async {
    final homeBloc = context.read<HomeBloc>();
    final unlockCubit = context.read<UnlockCubit>()..open();
    final unlocked = await showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: unlockCubit,
        child: UnlockDialog(category: category),
      ),
    );
    unlockCubit.dismiss();
    if (unlocked == true) {
      homeBloc.add(CategoryUnlocked(category.id));
    }
  }
}
