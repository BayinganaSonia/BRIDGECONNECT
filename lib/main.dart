import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'providers/app_providers.dart';
import 'screens/auth/login_screen.dart';
import 'screens/shared/onboarding_screen.dart';
import 'screens/startup/startup_home_screen.dart';
import 'screens/student/student_home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: BridgeConnectApp()));
}

class BridgeConnectApp extends ConsumerWidget {
  const BridgeConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final profileState = ref.watch(currentUserProfileProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BridgeConnect',
      theme: AppTheme.lightTheme,
      home: authState.when(
        data: (user) {
          if (user == null) {
            return const LoginScreen();
          }

          return profileState.when(
            data: (profile) {
              if (profile == null) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (!profile.isOnboarded) {
                return OnboardingScreen(role: profile.role);
              }

              if (profile.role.toLowerCase() == 'startup') {
                return const StartupHomeScreen();
              }

              return const StudentHomeScreen();
            },
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const Scaffold(
              body: Center(child: Text('Unable to load profile')),
            ),
          );
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => const Scaffold(
          body: Center(child: Text('Authentication unavailable')),
        ),
      ),
    );
  }
}
