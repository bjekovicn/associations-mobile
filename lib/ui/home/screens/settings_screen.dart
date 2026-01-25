import 'package:associations/ui/shared/common_button.dart';
import 'package:flutter/material.dart';

import '/core/gen/assets.gen.dart';
import '/ui/shared/common_switch.dart';
import '/core/extensions/extensions.dart';
import '/core/config/dependencies_config.dart';
import '/core/storage/shared_preferences_module.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Color(0xffead39d),
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(Assets.images.background.path),
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 50),
                Text(
                  'Postavke',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 70),
                //
                Text(
                  'Izaberi kontrole koje ćeš koristiti tokom igre',
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Dodir',
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    CommonSwitch(
                      initialValue: getIt<SharedPreferencesService>().useTilt,
                      onChanged: getIt<SharedPreferencesService>().setTilt,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pokret',
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                //
                Text(
                  'Omogući zvučni efekat prilikom svakog odgovora',
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Bez zvuka',
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    CommonSwitch(
                      initialValue: getIt<SharedPreferencesService>().useSound,
                      onChanged: getIt<SharedPreferencesService>().setSound,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sa zvukom',
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 70),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CommonButton(
                      onPressed: context.nav.pop,
                      text: 'Nazad',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
