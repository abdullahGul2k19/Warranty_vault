import 'package:flutter/foundation.dart';
import 'database_helper.dart';

/// App settings, saved in the SQLite settings table (FR12).
class AppSettings {
  static final ValueNotifier<int> warningDays = ValueNotifier<int>(7);

  static Future<void> load() async {
    warningDays.value = await DatabaseHelper.instance.getWarningDays();
  }

  static Future<void> setWarningDays(int days) async {
    warningDays.value = days;
    await DatabaseHelper.instance.setWarningDays(days);
  }
}