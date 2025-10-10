import 'package:flutter/material.dart';

import '/ui/shared/common_button.dart';
import '/ui/shared/common_dialog.dart';
import '/ui/shared/common_wrapper.dart';
import '/core/extensions/extensions.dart';

class RateGameDialog extends StatefulWidget {
  const RateGameDialog({super.key});

  @override
  State<RateGameDialog> createState() => _RateGameDialogState();
}

class _RateGameDialogState extends State<RateGameDialog> {
  var _selectedStars = 0;

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      children: [
        Text(
          'Oceni našu igru',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Podrži nas.Tvoja ocena na Play Store-u pomaže nam da se razvijamo i stvaramo još bolje igre.',
          textAlign: TextAlign.center,
          style: context.textTheme.labelLarge,
        ),
        const SizedBox(height: 24),
        CommonWrapper(
          child: FittedBox(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _selectedStars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 44,
                  ),
                  onPressed: () => setState(() {
                    _selectedStars = index + 1;
                  }),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CommonButton(
              text: 'Odustani',
              type: ButtonType.secondary,
              onPressed: () => context.nav.pop(_selectedStars >= 4),
            ),
            CommonButton(
              disabled: _selectedStars == 0,
              text: 'Nastavi',
              onPressed: () => context.nav.pop(_selectedStars >= 4),
            ),
          ],
        ),
      ],
    );
  }
}
