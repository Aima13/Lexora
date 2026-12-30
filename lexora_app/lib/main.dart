import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/lexora_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/case_provider.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/home/main_shell_screen.dart';
import 'screens/lawyer/lawyer_dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CaseProvider()),
      ],
      child: const LexoraApp(),
    ),
  );
}

class LexoraApp extends StatefulWidget {
  const LexoraApp({super.key});

  @override
  State<LexoraApp> createState() => _LexoraAppState();
}

enum _AppStage { splash, onboarding, signUp, signIn, home }

class _LexoraAppState extends State<LexoraApp> {
  _AppStage _stage = _AppStage.splash;

  @override
  Widget build(BuildContext context) {
    Widget screen;
    switch (_stage) {
      case _AppStage.splash:
        screen = SplashScreen(
          onAuthenticated: () => setState(() => _stage = _AppStage.home),
          onGetStarted: () {
            final auth = context.read<AuthProvider>();
            setState(() {
              _stage = auth.onboardingDone ? _AppStage.signUp : _AppStage.onboarding;
            });
          },
          onSignIn: () => setState(() => _stage = _AppStage.signIn),
        );
        break;
      case _AppStage.onboarding:
        screen = OnboardingScreen(
          onFinished: () => setState(() => _stage = _AppStage.signUp),
        );
        break;
      case _AppStage.signUp:
        screen = SignUpScreen(
          onSignedUp: () => setState(() => _stage = _AppStage.home),
        );
        break;
      case _AppStage.signIn:
        screen = SignInScreen(
          onSignedIn: () => setState(() => _stage = _AppStage.home),
        );
        break;
      case _AppStage.home:
        final role = context.watch<AuthProvider>().user?.role ?? 'user';
        screen = role == 'lawyer'
            ? LawyerDashboardScreen(
                onSignedOut: () => setState(() => _stage = _AppStage.splash),
              )
            : MainShellScreen(
                onSignedOut: () => setState(() => _stage = _AppStage.splash),
              );
        break;
    }

    return MaterialApp(
      title: 'Lexora',
      debugShowCheckedModeBanner: false,
      theme: LexoraTheme.light(),
      home: screen,
    );
  }
}
