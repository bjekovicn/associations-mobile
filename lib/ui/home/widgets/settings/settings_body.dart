import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/core/config/supported_languages.dart';
import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';
import '/ui/home/widgets/settings/settings_toggle_row.dart';
import '/ui/shared/screens/data_loading_screen.dart';
import '/ui/shared/state/reminder/reminder_cubit.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/common/common_button.dart';
import '/ui/common/inputs/common_dropdown.dart';

class SettingsBody extends StatefulWidget {
  const SettingsBody({super.key});

  @override
  State<SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<SettingsBody> {
  bool _isLoading = false;

  Future<void> _onLanguageChanged(String? value) async {
    if (value == null) {
      return;
    }
    if (value == context.read<SettingsCubit>().state.language) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await context.read<SettingsCubit>().changeLanguage(value);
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
                  style: context.textTheme.headlineSmall,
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
                      style: context.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SettingsToggleRow(
                  leftLabel: context.l10n.touchControl,
                  rightLabel: context.l10n.motionControl,
                  initialValue: context.watch<SettingsCubit>().state.useTilt,
                  onChanged: context.read<SettingsCubit>().setTilt,
                ),
                const SizedBox(height: 40),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.enableSoundEffect,
                      style: context.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SettingsToggleRow(
                  leftLabel: context.l10n.noSound,
                  rightLabel: context.l10n.withSound,
                  initialValue: context.watch<SettingsCubit>().state.useSound,
                  onChanged: context.read<SettingsCubit>().setSound,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.enableDescription,
                      style: context.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SettingsToggleRow(
                  leftLabel: context.l10n.off,
                  rightLabel: context.l10n.on,
                  initialValue:
                      context.watch<SettingsCubit>().state.showDescription,
                  onChanged: context.read<SettingsCubit>().setShowDescription,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.gameReminders,
                      style: context.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SettingsToggleRow(
                  leftLabel: context.l10n.off,
                  rightLabel: context.l10n.on,
                  initialValue: context.watch<ReminderCubit>().state.enabled,
                  onChanged: context.read<ReminderCubit>().setEnabled,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.selectLanguage,
                      style: context.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                CommonDropdown<String>(
                  value: context.watch<SettingsCubit>().state.language,
                  items: SupportedLanguage.values
                      .map((lang) => DropdownMenuItem(
                            value: lang.code,
                            child: Text(lang.label),
                          ))
                      .toList(),
                  onChanged: _onLanguageChanged,
                  type: CommonDropdownType.primary,
                  size: CommonDropdownSize.small,
                ),
                const SizedBox(height: 70),
                if (context.watch<SettingsCubit>().state.adPrivacy) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CommonButton(
                        onPressed: context.read<SettingsCubit>().showAdPrivacy,
                        text: context.l10n.adPrivacy,
                        type: CommonButtonType.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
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
