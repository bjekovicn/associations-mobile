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
        const Text(
          'Oceni našu igru',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
            hintText:
                'Reci nam šta nije u redu i pomozi nam da to rešimo zajedničkim snagama.\nPotrudi se da nam pošalješ konstruktivnu kritiku ili predlog da bismo mogli unaprediti dosadašnje rešenje.',
          ),
        ],
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CommonButton(
              text: 'Odustani',
              type: ButtonType.secondary,
              onPressed: context.nav.pop,
            ),
            CommonButton(
              disabled: _selectedStars == 0 && _commentController.text.isEmpty,
              text: _showCommentInput ? 'Pošalji' : 'Nastavi',
              onPressed: _onContinue,
            ),
          ],
        ),
      ],
    );
  }
}
