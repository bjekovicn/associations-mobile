import 'package:flutter/material.dart';

import '/ui/shared/common_button.dart';
import '/ui/shared/common_dialog.dart';
import '/ui/shared/common_wrapper.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/common_text_field.dart';
import '/ui/game/widgets/review_wrapper.dart';

class RateGameDialog extends StatefulWidget {
  const RateGameDialog({super.key});

  @override
  State<RateGameDialog> createState() => _RateGameDialogState();
}

class _RateGameDialogState extends State<RateGameDialog> {
  int _selectedStars = 0;
  bool _showCommentInput = false;
  final TextEditingController _commentController = TextEditingController();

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

    context.nav.pop(
      RatingResult(
        rating: _selectedStars,
        comment: _commentController.text.trim(),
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
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        CommonWrapper(
          child: FittedBox(
            child: Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _selectedStars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CommonButton(
              text: context.l10n.cancelAction,
              type: ButtonType.secondary,
              onPressed: context.nav.pop,
            ),
            CommonButton(
              disabled: _selectedStars == 0 && _commentController.text.isEmpty,
              text: _showCommentInput
                  ? context.l10n.submit
                  : context.l10n.continueAction,
              onPressed: _onContinue,
            ),
          ],
        ),
      ],
    );
  }
}
