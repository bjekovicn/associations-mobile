import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/widgets/inputs/common_switch.dart';

class SettingsToggleRow extends StatelessWidget {
  const SettingsToggleRow({
    super.key,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              leftLabel,
              style: context.textTheme.labelLarge,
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
              style: context.textTheme.labelLarge,
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
