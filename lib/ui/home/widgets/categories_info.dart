import 'package:flutter/material.dart';

import '/core/extensions/extensions.dart';

class CategoriesInfo extends StatelessWidget {
  const CategoriesInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Da biste koristili prilagođene kategorije, odaberite željene kategorije u nastavku dugim pritiskom na kategoriju. Podrazumevano će se koristiti nasumičan izbor.',
      style: context.textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
