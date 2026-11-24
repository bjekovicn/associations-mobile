import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class CommonNoData extends StatelessWidget {
  const CommonNoData({
    super.key,
    this.message,
  });
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, size: 40),
            const SizedBox(height: 12),
            Text(
              message ?? context.l10n.noDataFound,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
