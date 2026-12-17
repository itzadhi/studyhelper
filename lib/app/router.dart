import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/features/app_picker/presentation/app_picker_screen.dart';
import 'package:studyhelper/features/cooldown/presentation/cooldown_screen.dart';
import 'package:studyhelper/features/focus_session/presentation/focus_session_screen.dart';
import 'package:studyhelper/features/home/presentation/home_screen.dart';
import 'package:studyhelper/features/onboarding/presentation/onboarding_screen.dart';
import 'package:studyhelper/features/overnight/presentation/overnight_screen.dart';
import 'package:studyhelper/features/protection/presentation/enhanced_protection_screen.dart';
import 'package:studyhelper/features/protection/presentation/protection_screen.dart';

final initialRouteProvider = Provider<String>((ref) => '/onboarding');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: ref.watch(initialRouteProvider),
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/permissions',
        builder: (context, state) =>
            const OnboardingScreen(isSettingsMode: true),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/apps',
        builder: (context, state) => const AppPickerScreen(),
      ),
      GoRoute(
        path: '/cooldown',
        builder: (context, state) => const CooldownScreen(),
      ),
      GoRoute(
        path: '/focus',
        builder: (context, state) => const FocusSessionScreen(),
      ),
      GoRoute(
        path: '/overnight',
        builder: (context, state) => const OvernightScreen(),
      ),
      GoRoute(
        path: '/protection',
        builder: (context, state) => const ProtectionScreen(),
      ),
      GoRoute(
        path: '/protection/enhanced',
        builder: (context, state) => const EnhancedProtectionScreen(),
      ),
    ],
  );
});
