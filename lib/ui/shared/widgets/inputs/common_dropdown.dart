import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

enum DropdownType { primary, secondary, tertiary }

enum DropdownSize { small, medium, large }

class CommonDropdown<T> extends StatelessWidget {
  const CommonDropdown({
    super.key,
    required this.value,
    required this.items,
    this.onChanged,
    this.type = DropdownType.primary,
    this.size = DropdownSize.medium,
    this.disabled = false,
    this.width = 220,
    this.hint,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final DropdownType type;
  final DropdownSize size;
  final bool disabled;
  final double width;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final isEnabled = !disabled && onChanged != null;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: SizedBox(
        width: width,
        child: DropdownButtonHideUnderline(
          child: DropdownButtonFormField<T>(
            initialValue: value,
            hint: hint != null ? Text(hint!) : null,
            isExpanded: true,
            icon: Icon(Icons.keyboard_arrow_down_rounded,
                color: context.colors.primary),
            decoration: InputDecoration(
              contentPadding: _padding(),
              filled: true,
              fillColor: Colors.transparent,
              enabledBorder: _border(context.colors.primary),
              focusedBorder: _border(context.colors.primary, width: 2.5),
              disabledBorder: _border(context.colors.disabledBorder),
            ),
            style: _textStyle(context).copyWith(
              color: context.colors.primary,
            ),
            dropdownColor: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            menuMaxHeight: 300,
            items: items.map((item) {
              return DropdownMenuItem<T>(
                value: item.value,
                enabled: item.enabled,
                child: DefaultTextStyle(
                  style: _textStyle(context).copyWith(
                    color: context.colors.primary,
                  ),
                  child: item.child,
                ),
              );
            }).toList(),
            onChanged: isEnabled ? onChanged : null,
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.5}) {
    if (type == DropdownType.tertiary) {
      return const OutlineInputBorder(borderSide: BorderSide.none);
    }
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  TextStyle _textStyle(BuildContext context) => switch (size) {
        DropdownSize.small => context.textTheme.labelLarge!,
        DropdownSize.medium => context.textTheme.titleSmall!,
        DropdownSize.large => context.textTheme.titleMedium!,
      };

  EdgeInsets _padding() => switch (size) {
        DropdownSize.small =>
          const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        DropdownSize.medium =>
          const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        DropdownSize.large =>
          const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      };
}
