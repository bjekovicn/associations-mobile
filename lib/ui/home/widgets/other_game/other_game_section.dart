import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/ui/home/state/other_game/other_game_cubit.dart';
import '/ui/home/state/other_game/other_game_state.dart';
import '/ui/home/widgets/other_game/other_game_card.dart';

/// The card with its space above, or nothing when it is closed or off.
class OtherGameSection extends StatelessWidget {
  const OtherGameSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OtherGameCubit, OtherGameState>(
      builder: (context, state) {
        if (!state.visible) {
          return const SizedBox.shrink();
        }
        final cubit = context.read<OtherGameCubit>();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: OtherGameCard(onOpen: cubit.open, onClose: cubit.dismiss),
        );
      },
    );
  }
}
