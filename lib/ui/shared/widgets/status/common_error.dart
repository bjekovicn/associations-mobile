import 'package:material_ui/material_ui.dart';

import '/core/error_handling/failure.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/widgets/status/common_error_icon.dart';

class CommonError extends StatelessWidget {
  const CommonError({
    super.key,
    this.failure,
  });
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              failure?.message ?? context.l10n.errorOccurred,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (failure != null)
              CommonErrorIcon(failureCode: failure!.code)
            else
              const Icon(Icons.info, size: 40),
          ],
        ),
      ),
    );
  }
}
