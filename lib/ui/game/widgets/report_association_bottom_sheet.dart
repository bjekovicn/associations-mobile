import 'package:flutter/material.dart';
import '/ui/home/widgets/styled_button.dart';
import '/ui/shared/common_bottom_sheet.dart';

class ReportAssociationBottomSheet extends StatefulWidget {
  const ReportAssociationBottomSheet({super.key});

  @override
  State<ReportAssociationBottomSheet> createState() =>
      _ReportAssociationBottomSheetState();
}

class _ReportAssociationBottomSheetState
    extends State<ReportAssociationBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  static const int _maxLength = 100;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isNotEmpty) {
      // TODO: implementirati slanje komentara sa _controller.text
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonBottomSheet(
      title: 'Prijavi grešku u asocijaciji',
      children: [
        TextField(
          maxLines: 4,
          controller: _controller,
          maxLength: _maxLength,
          decoration: InputDecoration(
            hintText:
                'Opišite u čemu je problem – na primer: netačan naziv, pogrešna kategorija, greška u kucanju...',
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            fillColor: Colors.white,
            filled: true,
          ),
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final isEmpty = value.text.isEmpty;
            return StyledButton(
              padding: const EdgeInsets.symmetric(vertical: 8),
              onTap: isEmpty ? null : _submit,
              disabled: isEmpty,
              child: const Text(
                'Pošalji',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
