import 'package:flutter/material.dart';

import '/core/extensions/extensions.dart';

class CategoriesInfo extends StatelessWidget {
  const CategoriesInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Odaberi željene kategorije za igru pritiskom na određenu kategoriju u nastavku. U slučaju da nijedna kategorija nije izabrana koristiće se nasumičan izbor.',
      textAlign: TextAlign.center,
      style: context.textTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
