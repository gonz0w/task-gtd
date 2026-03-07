import 'package:flutter/material.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:task_gtd/bootstrap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Unregister all hotkeys before runApp for hot reload safety.
  // Matches hotkey_manager example pattern — prevents duplicate registrations.
  await hotKeyManager.unregisterAll();

  await bootstrap();
}
