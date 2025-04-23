import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void call(VoidCallback action) {
    if (_timer?.isActive ?? false) {
      log('RETURNED');
      return;
    }

    action();
    _timer = Timer(delay, () {});
  }

  void dispose() {
    _timer?.cancel();
  }
}
