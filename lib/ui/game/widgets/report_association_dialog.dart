import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/shared/common_button.dart';
import '/ui/shared/common_dialog.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/state/feedback_cubit.dart';
import '/ui/home/state/feedback_state.dart';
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

  String get _trimmedComment => _controller.text.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onReportResult(BuildContext context, FeedbackState state) {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    Navigator.of(context).pop();

    if (state.status == FeedbackStatus.success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.errorReportSuccess),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (state.status == FeedbackStatus.failure) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.errorReportFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackCubit, FeedbackState>(
      listenWhen: (_, current) =>
          current.kind == FeedbackKind.associationReport,
      listener: _onReportResult,
      child: CommonDialog(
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
      ),
    );
  }

  void _submit() {
    final trimmedComment = _trimmedComment;
    if (trimmedComment.isEmpty) return;

    context.read<FeedbackCubit>().reportAssociation(
          association: widget.association.name,
          category: widget.association.category.name,
          report: trimmedComment,
        );
  }
}
