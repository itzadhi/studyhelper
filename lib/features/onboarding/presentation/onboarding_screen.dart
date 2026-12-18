import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/protection/application/protection_controller.dart';
import 'package:studyhelper/shared/widgets/lumi_mascot.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.isSettingsMode = false});

  final bool isSettingsMode;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionStatusProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final statusAsync = ref.watch(permissionStatusProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              sliver: SliverList.list(
                children: [
                  _TopBar(
                    isSettingsMode: widget.isSettingsMode,
                    isDark: themeMode == ThemeMode.dark,
                    onToggleTheme: () =>
                        ref.read(themeModeProvider.notifier).toggleDarkLight(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (!widget.isSettingsMode) ...[
                    _HeroBanner(colors: colors),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _PrivacyDisclosureCard(colors: colors),
                  const SizedBox(height: AppSpacing.xl),
                  statusAsync.when(
                    data: (status) => _PermissionList(
                      status: status,
                      onRequest: (type) => ref
                          .read(permissionStatusProvider.notifier)
                          .request(type),
                    ),
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (err, _) => Text(
                      'Could not read permission status: $err',
                      style: TextStyle(color: colors.accentBlush),
                    ),
                  ),
                  if (!widget.isSettingsMode) ...[
                    const SizedBox(height: AppSpacing.xl),
                    _ProtectionModeCard(
                      isProtected:
                          ref
                              .watch(protectionStateProvider)
                              .valueOrNull
                              ?.status ==
                          ProtectionLevel.protected,
                      onSetup: () => context.push('/protection'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: colors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        border: Border.all(color: colors.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Optional: Local Internet Blocker (VPN)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'A local VPN that only blocks the apps you pick — no traffic ever leaves your phone.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: () => ref
                                .read(vpnStateProvider.notifier)
                                .requestConsent(),
                            child: Text(
                              (ref
                                          .watch(vpnStateProvider)
                                          .valueOrNull
                                          ?.hasConsent ??
                                      false)
                                  ? 'Local VPN Ready ✓'
                                  : 'Allow Local VPN',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _ContinueSection(
                      coreGranted:
                          statusAsync.valueOrNull?.coreGranted ?? false,
                      grantedCount: statusAsync.valueOrNull?.grantedCount ?? 0,
                      onContinue: () => context.go('/home'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isSettingsMode,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isSettingsMode;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final canPop = isSettingsMode || context.canPop();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (canPop) ...[
              IconButton(
                tooltip: 'Back',
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              isSettingsMode ? 'Permissions' : 'StudyHelper',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        IconButton.filledTonal(
          tooltip: isDark
              ? 'Switch to Light theme'
              : 'Switch to Study Dark theme',
          style: IconButton.styleFrom(
            backgroundColor: colors.bgSurfaceAlt,
            foregroundColor: colors.textPrimary,
          ),
          onPressed: onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% OFFLINE • OPEN SOURCE',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                    color: colors.accentLavender,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Control Your Scroll,\nNot Algorithms',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Zero accounts, zero telemetry, zero internet permission. Everything stays on your device.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          LumiMascot(size: 86, accentColor: colors.accentSky),
        ],
      ),
    );
  }
}

class _PrivacyDisclosureCard extends StatelessWidget {
  const _PrivacyDisclosureCard({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.bgSurfaceAlt,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: colors.accentMint,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accessibility & Privacy Promise',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'StudyHelper uses Accessibility only to see which app is in the foreground and protect its own settings while a lock is active. It never reads or stores screen text.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionList extends StatelessWidget {
  const _PermissionList({required this.status, required this.onRequest});

  final PermissionStatus status;
  final ValueChanged<PermissionType> onRequest;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        type: PermissionType.usageAccess,
        title: 'Usage Access',
        why: 'Reads UsageEvents locally to measure accurate screen time and consecutive-use streaks.',
        granted: status.usageAccess,
        optional: false,
        icon: Icons.bar_chart_rounded,
      ),
      (
        type: PermissionType.accessibility,
        title: 'Accessibility Service',
        why: 'Detects the active app package name in real time so blocks trigger instantly.',
        granted: status.accessibility,
        optional: false,
        icon: Icons.visibility_outlined,
      ),
      (
        type: PermissionType.overlay,
        title: 'Display Over Other Apps',
        why: 'Shows the calm block & breathing screen immediately over blocked apps.',
        granted: status.overlay,
        optional: false,
        icon: Icons.layers_outlined,
      ),
      (
        type: PermissionType.notifications,
        title: 'Notifications',
        why: 'Keeps the native blocking service alive and shows active cooldown timers.',
        granted: status.notifications,
        optional: false,
        icon: Icons.notifications_none_rounded,
      ),
      (
        type: PermissionType.batteryOptimization,
        title: 'Unrestricted Battery',
        why: 'Prevents Android Doze and OEM task killers from stopping your focus sessions.',
        granted: status.batteryOptimization,
        optional: false,
        icon: Icons.battery_charging_full_rounded,
      ),
      (
        type: PermissionType.deviceAdmin,
        title: 'Device Admin (Optional)',
        why: 'Adds uninstall friction so you cannot remove StudyHelper in one impulsive tap during a lock.',
        granted: status.deviceAdmin,
        optional: true,
        icon: Icons.shield_outlined,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Permission Setup', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        for (final item in items) ...[
          _PermissionTile(
            title: item.title,
            why: item.why,
            granted: item.granted,
            optional: item.optional,
            icon: item.icon,
            onTap: () => onRequest(item.type),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.title,
    required this.why,
    required this.granted,
    required this.optional,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String why;
  final bool granted;
  final bool optional;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rawBadgeColor = granted
        ? colors.accentMint
        : (optional ? colors.accentSky : colors.accentBlush);
    final badgeFg = isDark
        ? rawBadgeColor
        : Color.lerp(rawBadgeColor, colors.textPrimary, 0.62)!;
    final badgeBg = isDark
        ? rawBadgeColor.withValues(alpha: 0.16)
        : rawBadgeColor.withValues(alpha: 0.42);
    final badgeText = granted
        ? 'Granted'
        : (optional ? 'Optional' : 'Required');

    return Material(
      color: colors.bgSurface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: granted ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(
              color: granted
                  ? colors.accentMint.withValues(alpha: 0.45)
                  : colors.borderSubtle,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.bgSurfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                ),
                child: Icon(icon, color: colors.textPrimary, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: badgeFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(why, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueSection extends StatelessWidget {
  const _ContinueSection({
    required this.coreGranted,
    required this.grantedCount,
    required this.onContinue,
  });

  final bool coreGranted;
  final int grantedCount;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$grantedCount of 6 permissions enabled',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: coreGranted ? onContinue : null,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accentLavender,
            foregroundColor: colors.bgCanvas,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
          child: const Text(
            'Continue to StudyHelper',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        if (!coreGranted) ...[
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: onContinue,
            child: Text(
              'Preview Dashboard anyway',
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProtectionModeCard extends StatelessWidget {
  const _ProtectionModeCard({required this.isProtected, required this.onSetup});

  final bool isProtected;
  final VoidCallback onSetup;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.cardLavender.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: colors.accentLavender.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_rounded,
                color: colors.accentLavender,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Protection Mode (Recommended)',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (isProtected)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accentLavender,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'Active',
                    style: TextStyle(
                      color: colors.onAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "If you turn this on, you can't switch StudyHelper off or uninstall "
            'it for 30 days after you request it. Requires a PIN and typed '
            'commitment phrase. Optional — you can also set this up later in Settings.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onSetup,
            icon: Icon(
              isProtected
                  ? Icons.verified_user_rounded
                  : Icons.lock_outline_rounded,
              size: 18,
            ),
            label: Text(
              isProtected
                  ? 'Manage 30-Day Protection'
                  : 'Set Up 30-Day Protection',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.textPrimary,
              side: BorderSide(color: colors.accentLavender),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
