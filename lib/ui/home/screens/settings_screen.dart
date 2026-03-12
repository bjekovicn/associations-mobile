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
    final settingsLabelStyle = context.textTheme.labelLarge?.copyWith(
      fontSize: (context.textTheme.labelLarge?.fontSize ?? 16) + 2,
      fontWeight: FontWeight.w700,
    );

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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.selectControlsForGame,
                      style: settingsLabelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsToggleRow(
                  leftLabel: context.l10n.touchControl,
                  rightLabel: context.l10n.motionControl,
                  initialValue: getIt<SharedPreferencesService>().useTilt,
                  onChanged: getIt<SharedPreferencesService>().setTilt,
                ),
                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.enableSoundEffect,
                      style: settingsLabelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsToggleRow(
                  leftLabel: context.l10n.noSound,
                  rightLabel: context.l10n.withSound,
                  initialValue: getIt<SharedPreferencesService>().useSound,
                  onChanged: getIt<SharedPreferencesService>().setSound,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.enableDescription,
                      style: settingsLabelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsToggleRow(
                  leftLabel: context.l10n.off,
                  rightLabel: context.l10n.on,
                  initialValue:
                      getIt<SharedPreferencesService>().showDescription,
                  onChanged:
                      getIt<SharedPreferencesService>().setShowDescription,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.selectLanguage,
                      style: settingsLabelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                CommonDropdown<String>(
                  value: getIt<SharedPreferencesService>().language,
                  items: const [
                    DropdownMenuItem(value: 'sr', child: Text('🇷🇸 Srpski')),
                    DropdownMenuItem(value: 'en', child: Text('🇬🇧 English')),
                    DropdownMenuItem(value: 'de', child: Text('🇩🇪 Deutsch')),
                    DropdownMenuItem(value: 'it', child: Text('🇮🇹 Italiano')),
                    DropdownMenuItem(value: 'es', child: Text('🇪🇸 Espanol')),
                    DropdownMenuItem(value: 'no', child: Text('🇳🇴 Norsk')),
                    DropdownMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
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

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.leftLabel,
    required this.rightLabel,
    required this.initialValue,
    required this.onChanged,
  });

  final String leftLabel;
  final String rightLabel;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textStyle = context.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              leftLabel,
              style: textStyle,
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 12),
          CommonSwitch(
            initialValue: initialValue,
            onChanged: onChanged,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              rightLabel,
              style: textStyle,
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
