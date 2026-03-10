import 'package:associations/core/storage/seed_service.dart';
import 'package:associations/ui/shared/common_dropdown.dart';
import 'package:flutter/material.dart';

import '/core/gen/assets.gen.dart';
import '/ui/shared/common_switch.dart';
import '/ui/shared/data_loading_screen.dart';
import '/ui/shared/common_button.dart';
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
        body: _SettingsBody(),
      ),
    );
  }
}

class _SettingsBody extends StatefulWidget {
  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  bool _isLoading = false;

  Future<void> _onLanguageChanged(String? value) async {
    if (value == null) return;
    if (value == getIt<SharedPreferencesService>().language) return;

    setState(() => _isLoading = true);

    try {
      await getIt<SeedService>().reseedForLanguageChange(language: value);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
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
                  context.l10n.settings,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 70),
                // ...existing code...
                Text(
                  context.l10n.selectControlsForGame,
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.l10n.touchControl,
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
                      context.l10n.motionControl,
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                Text(
                  context.l10n.enableSoundEffect,
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.l10n.noSound,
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
                      context.l10n.withSound,
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Text(
                  context.l10n.enableDescription,
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.l10n.off,
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    CommonSwitch(
                      initialValue:
                          getIt<SharedPreferencesService>().showDescription,
                      onChanged:
                          getIt<SharedPreferencesService>().setShowDescription,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.on,
                      style: context.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Text(
                  context.l10n.selectLanguage,
                  style: context.textTheme.labelLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                CommonDropdown<String>(
                  value: getIt<SharedPreferencesService>().language,
                  items: const [
                    DropdownMenuItem(value: 'sr', child: Text('🇷🇸 Srpski')),
                    DropdownMenuItem(value: 'en', child: Text('🇬🇧 English')),
                    DropdownMenuItem(value: 'de', child: Text('🇩🇪 Deutsch')),
                  ],
                  onChanged: _onLanguageChanged,
                  type: DropdownType.primary,
                  size: DropdownSize.small,
                ),
                const SizedBox(height: 70),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CommonButton(
                      onPressed: context.nav.pop,
                      text: context.l10n.back,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: const DataLoadingScreen(),
          ),
      ],
    );
  }
}
