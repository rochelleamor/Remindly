import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'models/models.dart';
import 'repositories/app_repository.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ScholarPulseApp());
}

class ScholarPulseApp extends StatefulWidget {
  const ScholarPulseApp({super.key, this.repository});

  final AppDataRepository? repository;

  @override
  State<ScholarPulseApp> createState() => _ScholarPulseAppState();
}

class _ScholarPulseAppState extends State<ScholarPulseApp> {
  late final AppState _appState;
  bool _sessionReady = false;
  bool _splashCompleted = false;

  @override
  void initState() {
    super.initState();
    _appState = AppState(repository: widget.repository);
    _restore();
  }

  Future<void> _restore() async {
    try {
      await _appState.restoreSession();
    } catch (_) {
      // Fall back to login screen if session restore fails.
    } finally {
      if (mounted) {
        setState(() => _sessionReady = true);
      }
    }
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remindly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: !_splashCompleted
          ? SplashScreen(
              sessionReady: _sessionReady,
              onCompleted: () => setState(() => _splashCompleted = true),
            )
          : ListenableBuilder(
              listenable: _appState,
              builder: (context, _) {
                if (_appState.isAuthenticated) {
                  return HomeShell(
                    appState: _appState,
                    onSignOut: () => _appState.signOut(),
                  );
                }
                return LoginScreen(
                  appState: _appState,
                  onAuthenticated: () {},
                );
              },
            ),
    );
  }
}
