import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '/di.dart';
import '/ui/shared/common_dialog.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/styled_button.dart';
import '/core/config/app_config_module.dart';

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
        StyledButton(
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
        StyledButton(
          disabled: _selectedStars == 0,
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: const Text(
            'Pošalji',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          onTap: () {
            if (_selectedStars >= 4) {
              launchUrl(
                Uri.parse(getIt<AppConfig>().googlePlayUrl),
                mode: LaunchMode.externalApplication,
              );
              return context.nav.pop(true);
            }
            return context.nav.pop(false);
          },
        ),
      ],
    );
  }
}
