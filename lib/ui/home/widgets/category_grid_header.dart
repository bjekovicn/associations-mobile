import 'package:flutter/material.dart';
import '/core/extensions/extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/home/state/home_bloc.dart';
import '/ui/home/state/home_event.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/styled_button.dart';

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
