import 'dart:async';
import 'package:material_ui/material_ui.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void call(VoidCallback action) {
    if (_timer?.isActive ?? false) {
      return;
    }

    action();
    _timer = Timer(delay, () {});
  }

  void dispose() {
    _timer?.cancel();
  }
}
