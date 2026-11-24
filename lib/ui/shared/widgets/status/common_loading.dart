import 'package:cupertino_ui/cupertino_ui.dart';

class CommonLoading extends StatelessWidget {
  const CommonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CupertinoActivityIndicator(
        radius: 26,
      ),
    );
  }
}
