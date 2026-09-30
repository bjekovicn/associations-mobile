import 'package:flutter/material.dart';

import '/ui/shared/common_button.dart';
import '/ui/shared/common_dialog.dart';
import '/core/extensions/extensions.dart';
import '/core/config/dependencies_config.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/feedback/domain/repositories/feedback_repository.dart';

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

  String get _trimmedComment => _controller.text.trim();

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
          '${context.l10n.reportAssociationError}\n${widget.association.name}',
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
          decoration: InputDecoration(
            hintText: context.l10n.reportErrorHint,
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
            final isEmpty = value.text.trim().isEmpty;
            return CommonButton(
              onPressed: isEmpty ? null : _submit,
              disabled: isEmpty,
              text: context.l10n.send,
            );
          },
        ),
      ],
    );
  }

  void _submit() async {
    final trimmedComment = _trimmedComment;
    if (trimmedComment.isEmpty) return;

    final result = await getIt<FeedbackRepository>().reportAssociation(
      association: widget.association.name,
      category: widget.association.category.name,
      report: trimmedComment,
    );

    if (!mounted) return;

    result.fold(
      (failure) {
        Navigator.of(context).pop();
        context.sm.showSnackBar(
          SnackBar(
            content: Text(context.l10n.errorReportFailed),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      (success) {
        Navigator.of(context).pop();
        context.sm.showSnackBar(
          SnackBar(
            content: Text(context.l10n.errorReportSuccess),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
