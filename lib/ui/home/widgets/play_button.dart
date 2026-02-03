import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/home/state/home_bloc.dart';
import '/ui/shared/common_wrapper.dart';
import '/ui/home/state/home_state.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/game_type_chip.dart';

class PlayButton extends StatelessWidget {
  const PlayButton({
    super.key,
    required this.onTap,
  });
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          CommonWrapper(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_arrow_outlined,
                  size: 40,
                  color: Colors.amber,
                ),
                Text(
                  context.l10n.startGame,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleLarge!.copyWith(
                    color: Colors.amber,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          BlocBuilder<HomeBloc, HomeState>(
            builder: (_, state) {
              if (state is CategoryLoaded &&
                  state.categories.any((e) => e.isSelected)) {
                return GameTypeChip(
                  color: Colors.amber,
                  child: Text(
                    context.l10n.customGame,
                    style: context.textTheme.labelMedium!.copyWith(
                      color: Color(0xff371F41),
                    ),
                  ),
                );
              }
              return GameTypeChip(
                color: Color(0xff371F41),
                child: Text(
                  context.l10n.randomGame,
                  style: context.textTheme.labelMedium!.copyWith(
                    color: Colors.amber,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
