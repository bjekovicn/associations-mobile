import 'package:material_ui/material_ui.dart';

import '/core/extensions/extensions.dart';
import '/ui/shared/state/review/review_state.dart';
import '/ui/shared/widgets/common_button.dart';
import '/ui/shared/widgets/inputs/common_text_field.dart';
import '/ui/shared/widgets/overlays/common_dialog.dart';
import '/ui/shared/widgets/overlays/common_wrapper.dart';

class RateGameDialog extends StatefulWidget {
  const RateGameDialog({super.key});

  @override
  State<RateGameDialog> createState() => _RateGameDialogState();
}

class _RateGameDialogState extends State<RateGameDialog> {
  int _selectedStars = 0;
  bool _showCommentInput = false;
  final TextEditingController _commentController = TextEditingController();

  String get _trimmedComment => _commentController.text.trim();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (_selectedStars <= 3 && !_showCommentInput) {
      setState(() => _showCommentInput = true);
      return;
    }

    if (_showCommentInput && _trimmedComment.isEmpty) {
      return;
    }

    context.nav.pop(
      RatingResult(
        rating: _selectedStars,
        comment: _trimmedComment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      children: [
        Text(
          context.l10n.rateOurGame,
          textAlign: TextAlign.center,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        CommonWrapper(
          child: FittedBox(
            child: Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _selectedStars ? Icons.star : Icons.star_border,
                    color: context.colors.accent,
                    size: 44,
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedStars = index + 1;
                      _showCommentInput = false;
                      _commentController.clear();
                    });
                  },
                );
              }),
            ),
          ),
        ),
        if (_showCommentInput) ...[
          const SizedBox(height: 20),
          CommonTextField(
            controller: _commentController,
            hintText: context.l10n.rateGameHint,
          ),
        ],
        const SizedBox(height: 30),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _commentController,
          builder: (context, value, _) {
            final trimmedComment = value.text.trim();
            final isDisabled = _selectedStars == 0 ||
                (_showCommentInput && trimmedComment.isEmpty);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                CommonButton(
                  text: context.l10n.cancelAction,
                  type: ButtonType.secondary,
                  onPressed: context.nav.pop,
                ),
                CommonButton(
                  disabled: isDisabled,
                  text: _showCommentInput
                      ? context.l10n.submit
                      : context.l10n.continueAction,
                  onPressed: isDisabled ? null : _onContinue,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
