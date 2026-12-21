import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/associations/domain/entities/association_entity.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/state/feedback/feedback_cubit.dart';
import '/ui/shared/state/feedback/feedback_state.dart';
import '/ui/shared/widgets/common_button.dart';
import '/ui/shared/widgets/overlays/common_dialog.dart';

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
          backgroundColor: context.colors.success,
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
          current.kind == FeedbackKind.associationReport && !current.isSending,
      listener: _onReportResult,
      child: CommonDialog(
        children: [
          Text(
            '${context.l10n.reportAssociationError}\n${widget.association.name}',
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          TextField(
            maxLines: 4,
            controller: _controller,
            maxLength: _maxLength,
            decoration: InputDecoration(
              hintText: context.l10n.reportErrorHint,
              hintStyle: context.textTheme.bodySmall,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              fillColor: context.colors.surface,
              filled: true,
            ),
          ),
          const SizedBox(height: 20),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final isSending =
                  context.select((FeedbackCubit cubit) => cubit.state.isSending);
              final isDisabled = value.text.trim().isEmpty || isSending;
              return CommonButton(
                onPressed: isDisabled ? null : _submit,
                disabled: isDisabled,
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
    if (trimmedComment.isEmpty) {
      return;
    }

    context.read<FeedbackCubit>().reportAssociation(
          association: widget.association.name,
          category: widget.association.category.name,
          report: trimmedComment,
        );
  }
}
