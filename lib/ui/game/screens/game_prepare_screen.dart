import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/widgets/common_button.dart';

class GamePrepareScreen extends StatelessWidget {
  const GamePrepareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.l10n.gameStartsSoon,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          context.select((SettingsCubit cubit) => cubit.state.useTilt)
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CommonButton(
                      text: context.l10n.tiltInstructions,
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CommonButton(
                      text: context.l10n.touchInstructions,
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
