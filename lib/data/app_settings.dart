import 'package:flutter/foundation.dart';

/// Simple in-memory setting (FR12 UI only). Saving to storage comes in A3/A4.
class AppSettings {
  static final ValueNotifier<int> warningDays = ValueNotifier<int>(7);
}
