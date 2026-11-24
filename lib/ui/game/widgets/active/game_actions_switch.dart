import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/shared/widgets/inputs/common_switch.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/state/game/game_state.dart';
import '/core/extensions/extensions.dart';

class GameActionsSwitch extends StatelessWidget {
  const GameActionsSwitch({
    super.key,
    required this.onChanged,
    required this.value,
  });
  final void Function(bool) onChanged;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (_, state) {
        if (state is! NewAssociationGameState) {
          return SizedBox();
        }

        return Positioned(
          left: 0,
          right: 0,
          bottom: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.l10n.touchControl,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              CommonSwitch(
                initialValue: value,
                onChanged: onChanged,
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.motionControl,
                style: context.textTheme.titleMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}
