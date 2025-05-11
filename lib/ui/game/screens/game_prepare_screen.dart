import 'package:flutter/material.dart';

import '/di.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/styled_button.dart';
import '/core/storage/shared_preferences_module.dart';

class GamePrepareScreen extends StatelessWidget {
  const GamePrepareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Igra uskoro počinje\nDrži telefon u visini čela',
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          getIt<SharedPreferencesService>().useTilt
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StyledButton(
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 10,
                      ),
                      child: Text(
                        'Nagni NAPRED za TAČNO,\n'
                        'ili NAZAD za NETAČNO.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StyledButton(
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 10,
                      ),
                      child: Text(
                        'Klikni na ZELENO za TAČNO,\n'
                        'ili na CRVENO za NETAČNO.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
