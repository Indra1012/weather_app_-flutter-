import 'dart:async';
import 'package:flutter/foundation.dart';

/// Helper utility to debounce actions (e.g. search input).
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
