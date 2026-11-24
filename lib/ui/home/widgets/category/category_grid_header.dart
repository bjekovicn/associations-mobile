import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/shared/widgets/common_button.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';
import '/core/extensions/extensions.dart';

class CategoryGridHeader extends StatelessWidget {
  const CategoryGridHeader({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (_, state) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.categories,
              style: context.textTheme.headlineSmall,
            ),
            if (state is CategoryLoaded && state.hasSelection)
              CommonButton(
                text: context.l10n.cancel,
                size: ButtonSize.small,
                onPressed: () {
                  final homeBloc = context.read<HomeBloc>();
                  homeBloc.add(ClearSelectedCategories());
                },
              ),
          ],
        ),
      ),
    );
  }
}
