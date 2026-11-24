import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/shared/widgets/overlays/common_wrapper.dart';
import '/ui/home/state/home/home_state.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/game_setup/game_type_chip.dart';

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
                  color: context.colors.onPrimary,
                ),
                Text(
                  context.l10n.startGame,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleLarge!.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          BlocBuilder<HomeBloc, HomeState>(
            builder: (_, state) {
              if (state is CategoryLoaded && state.hasSelection) {
                return GameTypeChip(
                  color: context.colors.accent,
                  child: Text(
                    context.l10n.customGame,
                    style: context.textTheme.labelMedium!.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                );
              }
              return GameTypeChip(
                color: context.colors.primary,
                child: Text(
                  context.l10n.randomGame,
                  style: context.textTheme.labelMedium!.copyWith(
                    color: context.colors.onPrimary,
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
