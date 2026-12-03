import 'package:material_ui/material_ui.dart';

import 'ui/app_shell.dart';
import 'ui/auth_screens.dart';
import 'ui/design.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '차곡 · 주차의 순간을 편하게',
    debugShowCheckedModeBanner: false,
    theme: chagokTheme(),
    builder: (context, child) => ColoredBox(
      color: const Color(0xFFEFECE5),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
    home: const ChagokPreview(),
  );
}

class ChagokPreview extends StatefulWidget {
  const ChagokPreview({super.key});

  @override
  State<ChagokPreview> createState() => _ChagokPreviewState();
}

class _ChagokPreviewState extends State<ChagokPreview> {
  bool _loggedIn = false;
  bool _registering = false;
  String _plate = '123가 4567';
  String _vehicleType = 'SUV';

  @override
  Widget build(BuildContext context) {
    if (_loggedIn) {
      return AppShell(
        plate: _plate,
        vehicleType: _vehicleType,
        onLogout: () => setState(() => _loggedIn = false),
        onRegister: () => setState(() {
          _registering = true;
          _loggedIn = false;
        }),
      );
    }
    return Scaffold(
      body: _registering
          ? RegisterScreen(
              onBack: () => setState(() => _registering = false),
              onRegistered: (plate, type) => setState(() {
                _plate = plate;
                _vehicleType = type;
                _registering = false;
                _loggedIn = true;
              }),
            )
          : LoginScreen(
              onLogin: () => setState(() => _loggedIn = true),
              onRegister: () => setState(() => _registering = true),
            ),
    );
  }
}
