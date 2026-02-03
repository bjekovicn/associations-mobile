import 'package:flutter/material.dart';

import '/core/extensions/extensions.dart';

class CategoriesInfo extends StatelessWidget {
  const CategoriesInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.categoriesInfo,
      textAlign: TextAlign.center,
      style: context.textTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
