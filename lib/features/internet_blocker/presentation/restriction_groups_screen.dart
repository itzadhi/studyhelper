import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/invincible_lock_banner.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';

class RestrictionGroupsScreen extends ConsumerWidget {
  const RestrictionGroupsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vpnAsync = ref.watch(vpnStateProvider);
    final apps = ref.watch(installedAppsProvider).valueOrNull ?? const <AppInfo>[];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MascotHeader(
              headerColor: colors.cardLavender,
              mascotAccent: colors.accentLavender,
              mascotVariant: MascotVariant.starPurple,
              topBar: Row(
                children: [
                  if (!embedded) ...[
                    Material(
                      color: colors.bgCanvas.withValues(alpha: 0.2),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Back',
                        onPressed: () => context.pop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => _showNewGroupSheet(context, ref, apps),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New Group'),
                  ),
                ],
              ),
              eyebrow: 'Scheduled Offline Rules',
              heading: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30),
                  children: const [
                    TextSpan(text: 'Restriction '),
                    TextSpan(
                      text: 'Groups',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              (embedded ? 116 : AppSpacing.xxxl) +
                  MediaQuery.paddingOf(context).bottom,
            ),
            sliver: vpnAsync.when(
              data: (vpn) {
                if (vpn.groups.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const InvincibleLockBanner(),
                        Material(
                      color: colors.cardPeriwinkle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        side: BorderSide(
                          color: isDark
                              ? colors.accentPeriwinkle.withValues(alpha: 0.24)
                              : Colors.transparent,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          DoodleBackground(
                            kind: DoodleKind.bunnyMushroom,
                            size: 110,
                            left: -12,
                            bottom: -16,
                            opacity: isDark ? 0.34 : 0.38,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No groups yet',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Bundle apps like Social or Games and cut their internet automatically on a daily schedule.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: colors.textPrimary.withValues(alpha: 0.8),
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                FilledButton.icon(
                                  onPressed: () => _showNewGroupSheet(context, ref, apps),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Create First Group'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                      ],
                    ),
                  );
                }

                return SliverList.separated(
                  itemCount: vpn.groups.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final g = vpn.groups[index];
                    return Material(
                      color: colors.bgSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        side: BorderSide(color: colors.borderSubtle),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    g.name,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Switch(
                                  value: g.enabled,
                                  onChanged: (v) async {
                                    final ok = await ref
                                        .read(vpnStateProvider.notifier)
                                        .saveGroup(
                                          VpnGroup(
                                            id: g.id,
                                            name: g.name,
                                            packages: g.packages,
                                            enabled: v,
                                            scheduleEnabled: g.scheduleEnabled,
                                            startMinute: g.startMinute,
                                            endMinute: g.endMinute,
                                          ),
                                        );
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Locked outside Invincible Window.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Delete group',
                                  onPressed: () async {
                                    final ok = await ref
                                        .read(vpnStateProvider.notifier)
                                        .deleteGroup(g.id);
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Locked outside Invincible Window.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: [
                                TimerChip(
                                  label: g.scheduleEnabled
                                      ? '${_fmtMin(g.startMinute)} – ${_fmtMin(g.endMinute)}'
                                      : 'Always active',
                                ),
                                TimerChip(label: '${g.packages.length} app(s)'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => SliverToBoxAdapter(
                child: Text('Failed to load groups: $err'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmtMin(int m) {
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }

  Future<void> _showNewGroupSheet(
    BuildContext context,
    WidgetRef ref,
    List<AppInfo> apps,
  ) async {
    final nameCtrl = TextEditingController();
    var scheduleEnabled = true;
    var startHour = 22;
    var endHour = 7;
    final selected = <String>{};

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.bgSurface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.82,
            maxChildSize: 0.94,
            builder: (ctx, scrollCtrl) => Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Restriction Group',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Group name (e.g. Social Media)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      ActionChip(
                        label: const Text('Sleep 22–07'),
                        onPressed: () => setSheetState(() {
                          scheduleEnabled = true;
                          startHour = 22;
                          endHour = 7;
                        }),
                      ),
                      ActionChip(
                        label: const Text('Study 09–17'),
                        onPressed: () => setSheetState(() {
                          scheduleEnabled = true;
                          startHour = 9;
                          endHour = 17;
                        }),
                      ),
                      ActionChip(
                        label: const Text('Always'),
                        onPressed: () => setSheetState(() {
                          scheduleEnabled = false;
                        }),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Schedule active window'),
                    subtitle: Text(
                      scheduleEnabled
                          ? '${startHour.toString().padLeft(2, '0')}:00 – ${endHour.toString().padLeft(2, '0')}:00'
                          : 'Always active',
                    ),
                    value: scheduleEnabled,
                    onChanged: (v) => setSheetState(() => scheduleEnabled = v),
                  ),
                  if (scheduleEnabled)
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: startHour,
                            decoration: const InputDecoration(labelText: 'Start'),
                            items: [
                              for (var h = 0; h < 24; h++)
                                DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setSheetState(() => startHour = v);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: endHour,
                            decoration: const InputDecoration(labelText: 'End'),
                            items: [
                              for (var h = 0; h < 24; h++)
                                DropdownMenuItem(
                                  value: h,
                                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setSheetState(() => endHour = v);
                            },
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: apps.length,
                      itemBuilder: (ctx, i) {
                        final app = apps[i];
                        final checked = selected.contains(app.packageName);
                        return CheckboxListTile(
                          value: checked,
                          onChanged: (v) {
                            setSheetState(() {
                              if (v == true) {
                                selected.add(app.packageName);
                              } else {
                                selected.remove(app.packageName);
                              }
                            });
                          },
                          secondary: AppIconBadge(
                            label: app.appName,
                            iconBytes: app.iconBytes,
                            size: 36,
                          ),
                          title: Text(app.appName),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty || selected.isEmpty) return;
                        final id = 'grp_${DateTime.now().millisecondsSinceEpoch}';
                        await ref.read(vpnStateProvider.notifier).saveGroup(
                              VpnGroup(
                                id: id,
                                name: name,
                                packages: selected.toList(),
                                enabled: true,
                                scheduleEnabled: scheduleEnabled,
                                startMinute: startHour * 60,
                                endMinute: endHour * 60,
                              ),
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save Group'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
