import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/shared/common_button.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/shared/common_dialog.dart';
import '/core/extensions/extensions.dart';
import '/app/associations/domain/entities/association_entity.dart';

class ReportAssociationDialog extends StatefulWidget {
  const ReportAssociationDialog({
    super.key,
    required this.association,
  });

  final AssociationEntity association;

  @override
  State<ReportAssociationDialog> createState() =>
      _ReportAssociationDialogState();
}

class _ReportAssociationDialogState extends State<ReportAssociationDialog> {
  final _controller = TextEditingController();
  static const _maxLength = 100;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      children: [
        Text(
          'Prijavi grešku u asocijaciji:\n${widget.association.name}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          maxLines: 4,
          controller: _controller,
          maxLength: _maxLength,
          decoration: const InputDecoration(
            hintText:
                'Opišite u čemu je problem – na primer: netačan naziv, pogrešna kategorija, greška u kucanju...',
            hintStyle: TextStyle(
              fontSize: 12,
            ),
            border: OutlineInputBorder(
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
            return CommonButton(
              onPressed: isEmpty ? null : _submit,
              disabled: isEmpty,
              text: 'Pošalji',
            );
          },
        ),
      ],
    );
  }

  void _submit() async {
    if (_controller.text.isEmpty) return;

    final bloc = context.read<GameBloc>();
    final result = await bloc.addAssociationReport(
      widget.association,
      widget.association.category,
      _controller.text,
    );

    result.fold(
      (failure) {
        Navigator.of(context).pop();
        context.sm.showSnackBar(
          const SnackBar(
            content: Text('Došlo je do greške pri slanju prijave'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      (success) {
        Navigator.of(context).pop();
        context.sm.showSnackBar(
          const SnackBar(
            content: Text('Uspešno prijavljena greška u asocijaciji'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
