import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/features/app_picker/presentation/app_picker_screen.dart';
import 'package:studyhelper/features/changelog/presentation/changelog_screen.dart';
import 'package:studyhelper/features/cooldown/presentation/cooldown_screen.dart';
import 'package:studyhelper/features/focus_session/presentation/focus_session_screen.dart';
import 'package:studyhelper/features/home/presentation/home_screen.dart';
import 'package:studyhelper/features/internet_blocker/presentation/internet_blocker_screen.dart';
import 'package:studyhelper/features/internet_blocker/presentation/restriction_groups_screen.dart';
import 'package:studyhelper/features/internet_blocker/presentation/vpn_diagnostics_screen.dart';
import 'package:studyhelper/features/nsfw/presentation/nsfw_blocker_screen.dart';
import 'package:studyhelper/features/onboarding/presentation/onboarding_screen.dart';
import 'package:studyhelper/features/overnight/presentation/overnight_screen.dart';
import 'package:studyhelper/features/protection/presentation/invincible_window_screen.dart';
import 'package:studyhelper/features/protection/presentation/protection_screen.dart';
import 'package:studyhelper/features/restrictions/presentation/app_restrictions_screen.dart';
import 'package:studyhelper/features/restrictions/presentation/usage_diagnostics_screen.dart';

final initialRouteProvider = Provider<String>((ref) => '/onboarding');

CustomTransitionPage<void> _smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 210),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: ref.watch(initialRouteProvider),
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/permissions',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OnboardingScreen(isSettingsMode: true)),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) =>
            _smoothPage(state, const HomeScreen()),
      ),
      GoRoute(
        path: '/apps',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AppPickerScreen()),
      ),
      GoRoute(
        path: '/cooldown',
        pageBuilder: (context, state) =>
            _smoothPage(state, const CooldownScreen()),
      ),
      GoRoute(
        path: '/focus',
        pageBuilder: (context, state) =>
            _smoothPage(state, const FocusSessionScreen()),
      ),
      GoRoute(
        path: '/overnight',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OvernightScreen()),
      ),
      GoRoute(
        path: '/protection',
        pageBuilder: (context, state) =>
            _smoothPage(state, const ProtectionScreen()),
      ),
      GoRoute(
        path: '/invincible-window',
        pageBuilder: (context, state) =>
            _smoothPage(state, const InvincibleWindowScreen()),
      ),
      GoRoute(
        path: '/usage-diagnostics',
        pageBuilder: (context, state) =>
            _smoothPage(state, const UsageDiagnosticsScreen()),
      ),
      GoRoute(
        path: '/nsfw',
        pageBuilder: (context, state) =>
            _smoothPage(state, const NsfwBlockerScreen()),
      ),
      GoRoute(
        path: '/vpn',
        pageBuilder: (context, state) =>
            _smoothPage(state, const InternetBlockerScreen()),
      ),
      GoRoute(
        path: '/groups',
        pageBuilder: (context, state) =>
            _smoothPage(state, const RestrictionGroupsScreen()),
      ),
      GoRoute(
        path: '/vpn-diagnostics',
        pageBuilder: (context, state) =>
            _smoothPage(state, const VpnDiagnosticsScreen()),
      ),
      GoRoute(
        path: '/app-restrictions/:pkg',
        pageBuilder: (context, state) => _smoothPage(
          state,
          AppRestrictionsScreen(
            packageName: state.pathParameters['pkg'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/changelog',
        pageBuilder: (context, state) =>
            _smoothPage(state, const ChangelogScreen()),
      ),
    ],
  );
});
