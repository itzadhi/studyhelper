import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/cooldown/application/cooldown_controller.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/protection/application/protection_controller.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final perms = ref.watch(permissionStatusProvider).valueOrNull;
    final antiDoom = ref.watch(antiDoomConfigProvider).valueOrNull;
    final monitoredCount = ref.watch(monitoredAppsProvider).length;
    final protection = ref.watch(protectionStateProvider).valueOrNull;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            116 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ThemePreviewCard(
                        label: 'System',
                        mode: ThemeMode.system,
                        selected: themeMode == ThemeMode.system,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.system),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _ThemePreviewCard(
                        label: 'Light',
                        mode: ThemeMode.light,
                        selected: themeMode == ThemeMode.light,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _ThemePreviewCard(
                        label: 'Dark',
                        mode: ThemeMode.dark,
                        selected: themeMode == ThemeMode.dark,
                        colors: colors,
                        onTap: () => ref
                            .read(themeModeProvider.notifier)
                            .setMode(ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Focus & Engine',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.hourglass_bottom_rounded,
                    title: 'Anti-Doom Scrolling',
                    trailingText: (antiDoom != null && antiDoom.enabled)
                        ? '${antiDoom.usageMinutes}m / ${antiDoom.blockMinutes}m'
                        : 'Off',
                    colors: colors,
                    onTap: () => context.push('/cooldown'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.apps_rounded,
                    title: 'Monitored apps',
                    trailingText: '$monitoredCount apps',
                    colors: colors,
                    onTap: () => context.push('/apps'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.nights_stay_outlined,
                    title: 'Overnight block',
                    trailingText: 'Schedule',
                    colors: colors,
                    onTap: () => context.push('/overnight'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'App settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _SectionCard(
                colors: colors,
                children: [
                  _SettingsRow(
                    icon: Icons.shield_outlined,
                    title: '30-Day Protection',
                    trailingText: switch (protection?.status) {
                      ProtectionLevel.protected => 'Protected',
                      ProtectionLevel.requested => 'Cooling off',
                      ProtectionLevel.unlockWindow => 'Unlock window',
                      _ => 'Off',
                    },
                    colors: colors,
                    onTap: () => context.push('/protection'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.verified_user_outlined,
                    title: 'Permissions & Engine',
                    trailingText: perms == null
                        ? 'Check'
                        : '${perms.grantedCount}/6 granted',
                    colors: colors,
                    onTap: () => context.push('/permissions'),
                  ),
                  Divider(height: 1, color: colors.borderSubtle),
                  _SettingsRow(
                    icon: Icons.battery_saver_rounded,
                    title: 'OEM Battery & Autostart',
                    trailingText: 'System',
                    colors: colors,
                    onTap: () =>
                        ref.read(hostApiProvider).openOemBatterySettings(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.label,
    required this.mode,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final ThemeMode mode;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 82,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.tile),
                  border: Border.all(
                    color: selected
                        ? colors.accentLavender
                        : colors.borderSubtle,
                    width: selected ? 2.2 : 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _PhoneMockupPreview(mode: mode),
              ),
              if (selected)
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colors.accentLavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: colors.onAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? colors.textPrimary : colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneMockupPreview extends StatelessWidget {
  const _PhoneMockupPreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    if (mode == ThemeMode.system) {
      return Row(
        children: [
          Expanded(child: _HalfMockup(isDark: false)),
          Expanded(child: _HalfMockup(isDark: true)),
        ],
      );
    }
    return _HalfMockup(isDark: mode == ThemeMode.dark);
  }
}

class _HalfMockup extends StatelessWidget {
  const _HalfMockup({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.dark.bgCanvas : AppColors.light.bgCanvas;
    final card = isDark
        ? AppColors.dark.bgSurfaceAlt
        : AppColors.light.bgSurface;
    final bar = isDark
        ? AppColors.dark.borderSubtle
        : AppColors.light.borderSubtle;

    return Container(
      color: bg,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 4,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 22,
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.trailingText,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailingText;
  final AppColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.textPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(trailingText, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.colors, required this.children});

  final AppColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
