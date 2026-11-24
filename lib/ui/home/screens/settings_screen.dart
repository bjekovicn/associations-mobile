import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/settings/settings_body.dart';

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
        backgroundColor: context.colors.background,
        body: const SettingsBody(),
      ),
    );
  }
}
