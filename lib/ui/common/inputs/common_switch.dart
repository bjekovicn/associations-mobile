import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class CommonSwitch extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const CommonSwitch({
    super.key,
    required this.initialValue,
    this.onChanged,
  });

  @override
  State<CommonSwitch> createState() => _CommonSwitchState();
}

class _CommonSwitchState extends State<CommonSwitch> {
  late bool _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _currentValue = !_currentValue;
        });
        widget.onChanged?.call(_currentValue);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 54,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color:
              _currentValue ? context.colors.accent : context.colors.toggleOff,
        ),
        child: Row(
          mainAxisAlignment:
              _currentValue ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: context.colors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.toggleKnobShadow,
                      blurRadius: 3,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
