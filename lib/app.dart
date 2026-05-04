import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/simulator/screens/simulator_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '積立投資シミュレーター',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SimulatorScreen(),
    );
  }
}
