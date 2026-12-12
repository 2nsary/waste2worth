import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Appearance setting: text size for the whole app (saved on the device).
final appTextScale = ValueNotifier<double>(1.0);

Future<void> loadSettings() async {
  final p = await SharedPreferences.getInstance();
  appTextScale.value = p.getDouble('textScale') ?? 1.0;
}

Future<void> setTextScale(double v) async {
  appTextScale.value = v;
  final p = await SharedPreferences.getInstance();
  await p.setDouble('textScale', v);
}
