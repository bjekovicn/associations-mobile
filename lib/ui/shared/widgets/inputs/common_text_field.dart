import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class CommonTextField extends StatelessWidget {
  const CommonTextField({
    super.key,
    required this.controller,
    this.hintText,
  });
  final TextEditingController controller;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      maxLines: 6,
      controller: controller,
      maxLength: 500,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: context.textTheme.bodySmall,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        fillColor: context.colors.surface,
        filled: true,
      ),
    );
  }
}
