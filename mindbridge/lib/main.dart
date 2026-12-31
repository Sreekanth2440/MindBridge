import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_theme.dart';
import 'package:mindbridge/features/welcome/welcome_screen.dart';

void main() {
  runApp(const MindBridgeApp());
}

/// Root widget for the MindBridge application.
class MindBridgeApp extends StatelessWidget {
  const MindBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindBridge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}
