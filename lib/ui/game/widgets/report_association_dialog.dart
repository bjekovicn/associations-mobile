import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/gen/assets.gen.dart';
import '/ui/game/state/game_bloc.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/styled_button.dart';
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

  void _submit() async {
    if (_controller.text.isEmpty) return;

    final bloc = context.read<GameBloc>();
    final result = await bloc.addAssociationReport(
      widget.association.id,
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            fit: BoxFit.cover,
            image: AssetImage(Assets.image.background.path),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
            ],
          ),
        ),
      ),
    );
  }
}
