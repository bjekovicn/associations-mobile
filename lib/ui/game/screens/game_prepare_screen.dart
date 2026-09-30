import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/shared/common_button.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/state/settings_cubit.dart';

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
            style: context.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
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
