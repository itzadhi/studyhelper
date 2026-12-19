import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/core/utils/time_format.dart';
import 'package:studyhelper/features/app_picker/application/monitored_apps_controller.dart';
import 'package:studyhelper/features/internet_blocker/application/internet_blocker_controller.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/shared/widgets/app_icon_badge.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';
import 'package:studyhelper/shared/widgets/glass_container.dart';
import 'package:studyhelper/shared/widgets/invincible_lock_banner.dart';
import 'package:studyhelper/shared/widgets/mascot_header.dart';
import 'package:studyhelper/shared/widgets/timer_chip.dart';
import 'package:studyhelper/shared/widgets/usage_ring.dart';
import 'package:studyhelper/shared/widgets/window_chip.dart';

class RestrictionGroupsScreen extends ConsumerWidget {
  const RestrictionGroupsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vpnAsync = ref.watch(vpnStateProvider);
    final invincible = ref.watch(invincibleWindowProvider).valueOrNull;
    final isEditable =
        !(invincible?.enabled ?? false) || (invincible?.isOpen ?? true);
    final apps =
        ref.watch(installedAppsProvider).valueOrNull ?? const <AppInfo>[];
    final appsByPkg = {for (final a in apps) a.packageName: a};

    final scrollView = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: MascotHeader(
            headerColor: colors.cardLavender,
            mascotAccent: colors.accentLavender,
            mascotVariant: MascotVariant.dragonPurple,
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
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        const WindowChip(),
                        FilledButton.icon(
                          onPressed: isEditable
                              ? () => _showGroupWizard(context, ref, apps)
                              : () => _showLockedMsg(
                                  context,
                                  invincible?.opensAtLabel,
                                ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            minimumSize: const Size(0, 40),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            isEditable ? Icons.add_rounded : Icons.lock_rounded,
                            size: 18,
                          ),
                          label: Text(isEditable ? 'New' : 'Locked'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            eyebrow: 'Scheduled Offline Rules',
            heading: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 30),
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
              return SliverList.list(
                children: [
                  const InvincibleLockBanner(),
                  if (vpn.groups.isNotEmpty) ...[
                    _WeekMapCard(groups: vpn.groups),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (vpn.groups.isEmpty)
                    _EmptyGroupsCard(
                      isDark: isDark,
                      isEditable: isEditable,
                      onCreate: isEditable
                          ? () => _showGroupWizard(context, ref, apps)
                          : () => _showLockedMsg(
                              context,
                              invincible?.opensAtLabel,
                            ),
                    )
                  else
                    for (var i = 0; i < vpn.groups.length; i++) ...[
                      _GroupDoodleCard(
                        group: vpn.groups[i],
                        index: i,
                        appsByPkg: appsByPkg,
                        isEditable: isEditable,
                        onEdit: () => _showGroupWizard(
                          context,
                          ref,
                          apps,
                          existing: vpn.groups[i],
                        ),
                        onToggle: (v) async {
                          if (!isEditable) {
                            _showLockedMsg(context, invincible?.opensAtLabel);
                            return;
                          }
                          final g = vpn.groups[i];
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
                                  dailyLimitMinutes: g.dailyLimitMinutes,
                                  daysMask: g.daysMask,
                                  cutInternet: g.cutInternet,
                                ),
                              );
                          if (!ok && context.mounted) {
                            _showLockedMsg(context, invincible?.opensAtLabel);
                          }
                        },
                        onDelete: () async {
                          if (!isEditable) {
                            _showLockedMsg(context, invincible?.opensAtLabel);
                            return;
                          }
                          final ok = await ref
                              .read(vpnStateProvider.notifier)
                              .deleteGroup(vpn.groups[i].id);
                          if (!ok && context.mounted) {
                            _showLockedMsg(context, invincible?.opensAtLabel);
                          }
                        },
                      ),
                      if (i < vpn.groups.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                ],
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (err, _) =>
                SliverToBoxAdapter(child: Text('Failed to load groups: $err')),
          ),
        ),
      ],
    );

    if (embedded) {
      return ColoredBox(color: Colors.transparent, child: scrollView);
    }

    return Scaffold(body: scrollView);
  }

  void _showLockedMsg(BuildContext context, String? opensAt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opensAt != null
              ? 'Locked outside Invincible Window. Opens at $opensAt.'
              : 'Locked outside Invincible Window.',
        ),
      ),
    );
  }

  Future<void> _showGroupWizard(
    BuildContext context,
    WidgetRef ref,
    List<AppInfo> apps, {
    VpnGroup? existing,
  }) async {
    var step = 0;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var scheduleEnabled = existing?.scheduleEnabled ?? true;
    var startMin = existing?.startMinute ?? 22 * 60;
    var endMin = existing?.endMinute ?? 7 * 60;
    var dailyLimitMinutes = existing?.dailyLimitMinutes ?? 0;
    var cutInternet = existing?.cutInternet ?? true;
    final selected = <String>{...?existing?.packages};
    final initialMask = existing?.daysMask ?? 127;
    final selectedDays = List<bool>.generate(
      7,
      (d) => (initialMask & (1 << d)) != 0,
    );
    var appQuery = '';
    String? stepError;

    String fmtLocalTime(BuildContext ctx, int m) {
      final clamped = ((m % 1440) + 1440) % 1440;
      return TimeOfDay(hour: clamped ~/ 60, minute: clamped % 60).format(ctx);
    }

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.appColors.bgSurface,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setSheetState) {
            final colors = ctx.appColors;
            final filteredApps = apps.where((a) {
              if (appQuery.isEmpty) return true;
              final q = appQuery.toLowerCase();
              return a.appName.toLowerCase().contains(q) ||
                  a.packageName.toLowerCase().contains(q);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.86,
              maxChildSize: 0.95,
              builder: (ctx, scrollCtrl) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.xl + MediaQuery.viewInsetsOf(ctx).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Step ${step + 1} of 3 · ${const ['Preset & Name', 'Select Apps', 'Rules & Schedule'][step]}',
                              style: Theme.of(ctx).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          for (var s = 0; s < 3; s++) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                height: 6,
                                decoration: BoxDecoration(
                                  color: s <= step
                                      ? colors.accentLavender
                                      : colors.bgSurfaceAlt,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                ),
                              ),
                            ),
                            if (s < 2) const SizedBox(width: 6),
                          ],
                        ],
                      ),
                      if (stepError != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          stepError!,
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                            color: colors.accentBlush,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Expanded(
                        child: step == 0
                            ? ListView(
                                controller: scrollCtrl,
                                children: [
                                  TextField(
                                    controller: nameCtrl,
                                    onChanged: (_) {
                                      if (stepError != null) {
                                        setSheetState(() => stepError = null);
                                      }
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Group Name',
                                      hintText:
                                          'e.g. Social Media or Study Hours',
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    'Quick Presets',
                                    style: Theme.of(ctx).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.sm,
                                    children: [
                                      for (final p in const [
                                        (
                                          'Social Media',
                                          false,
                                          22 * 60,
                                          7 * 60,
                                          30,
                                        ),
                                        (
                                          'Study hours',
                                          true,
                                          9 * 60,
                                          17 * 60,
                                          0,
                                        ),
                                        ('Sleep', true, 22 * 60, 7 * 60, 0),
                                        (
                                          'Entertainment',
                                          false,
                                          20 * 60,
                                          23 * 60,
                                          45,
                                        ),
                                        ('Custom', false, 21 * 60, 7 * 60, 0),
                                      ])
                                        ActionChip(
                                          label: Text(p.$1),
                                          onPressed: () => setSheetState(() {
                                            stepError = null;
                                            if (nameCtrl.text.trim().isEmpty ||
                                                p.$1 != 'Custom') {
                                              nameCtrl.text = p.$1;
                                            }
                                            scheduleEnabled = p.$2;
                                            startMin = p.$3;
                                            endMin = p.$4;
                                            dailyLimitMinutes = p.$5;
                                          }),
                                        ),
                                    ],
                                  ),
                                ],
                              )
                            : step == 1
                            ? Column(
                                children: [
                                  TextField(
                                    onChanged: (v) => setSheetState(
                                      () => appQuery = v.trim(),
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Search apps...',
                                      prefixIcon: Icon(Icons.search_rounded),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Row(
                                    children: [
                                      TextButton(
                                        onPressed: () => setSheetState(() {
                                          stepError = null;
                                          selected.addAll(
                                            filteredApps.map(
                                              (a) => a.packageName,
                                            ),
                                          );
                                        }),
                                        child: const Text('Select visible'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            setSheetState(selected.clear),
                                        child: const Text('Clear'),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${selected.length} selected',
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: scrollCtrl,
                                      itemCount: filteredApps.length,
                                      itemBuilder: (ctx, i) {
                                        final app = filteredApps[i];
                                        return CheckboxListTile(
                                          value: selected.contains(
                                            app.packageName,
                                          ),
                                          onChanged: (v) => setSheetState(() {
                                            stepError = null;
                                            if (v == true) {
                                              selected.add(app.packageName);
                                            } else {
                                              selected.remove(app.packageName);
                                            }
                                          }),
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
                                ],
                              )
                            : ListView(
                                controller: scrollCtrl,
                                children: [
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Combined daily limit'),
                                    subtitle: Text(
                                      dailyLimitMinutes > 0
                                          ? '$dailyLimitMinutes min/day across all apps in group'
                                          : 'Off',
                                    ),
                                    value: dailyLimitMinutes > 0,
                                    onChanged: (v) => setSheetState(() {
                                      stepError = null;
                                      dailyLimitMinutes = v ? 30 : 0;
                                    }),
                                  ),
                                  if (dailyLimitMinutes > 0) ...[
                                    Slider(
                                      min: 5,
                                      max: 180,
                                      divisions: 35,
                                      value: dailyLimitMinutes.toDouble().clamp(
                                        5,
                                        180,
                                      ),
                                      onChanged: (d) => setSheetState(
                                        () => dailyLimitMinutes =
                                            (d / 5).round() * 5,
                                      ),
                                    ),
                                  ],
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Cut internet access'),
                                    subtitle: const Text(
                                      'Block network for group apps via local VPN',
                                    ),
                                    value: cutInternet,
                                    onChanged: (v) => setSheetState(() {
                                      stepError = null;
                                      cutInternet = v;
                                    }),
                                  ),
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text(
                                      'Active on daily schedule',
                                    ),
                                    value: scheduleEnabled,
                                    onChanged: (v) => setSheetState(() {
                                      stepError = null;
                                      scheduleEnabled = v;
                                    }),
                                  ),
                                  if (scheduleEnabled) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (var d = 0; d < 7; d++)
                                          FilterChip(
                                            label: Text(
                                              const [
                                                'Mon',
                                                'Tue',
                                                'Wed',
                                                'Thu',
                                                'Fri',
                                                'Sat',
                                                'Sun',
                                              ][d],
                                            ),
                                            selected: selectedDays[d],
                                            onSelected: (v) => setSheetState(
                                              () => selectedDays[d] = v,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Center(
                                      child: SizedBox(
                                        width: 156,
                                        height: 156,
                                        child: CustomPaint(
                                          painter: _ScheduleRingPainter(
                                            startMinute: startMin,
                                            endMinute: endMin,
                                            ringBg: colors.bgSurfaceAlt,
                                            ringActive: colors.accentLavender,
                                            textColor: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () async {
                                              final picked =
                                                  await showTimePicker12h(
                                                    context: ctx,
                                                    initialTime: TimeOfDay(
                                                      hour: startMin ~/ 60,
                                                      minute: startMin % 60,
                                                    ),
                                                  );
                                              if (picked != null) {
                                                setSheetState(
                                                  () => startMin =
                                                      picked.hour * 60 +
                                                      picked.minute,
                                                );
                                              }
                                            },
                                            child: Text(
                                              'Start: ${fmtLocalTime(ctx, startMin)}',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () async {
                                              final picked =
                                                  await showTimePicker12h(
                                                    context: ctx,
                                                    initialTime: TimeOfDay(
                                                      hour: endMin ~/ 60,
                                                      minute: endMin % 60,
                                                    ),
                                                  );
                                              if (picked != null) {
                                                setSheetState(
                                                  () => endMin =
                                                      picked.hour * 60 +
                                                      picked.minute,
                                                );
                                              }
                                            },
                                            child: Text(
                                              'End: ${fmtLocalTime(ctx, endMin)}',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                  ],
                                  Text(
                                    scheduleEnabled
                                        ? 'Preview: Active ${fmtLocalTime(ctx, startMin)} – ${fmtLocalTime(ctx, endMin)} for ${selected.length} app(s).'
                                        : (dailyLimitMinutes > 0
                                              ? 'Preview: $dailyLimitMinutes min/day limit for ${selected.length} app(s).'
                                              : 'Preview: Always blocks ${selected.length} app(s).'),
                                    style: Theme.of(ctx).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          if (step > 0) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setSheetState(() {
                                  stepError = null;
                                  step--;
                                }),
                                child: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: () async {
                                if (step == 0) {
                                  if (nameCtrl.text.trim().isEmpty) {
                                    setSheetState(
                                      () => stepError =
                                          'Please enter a group name.',
                                    );
                                    return;
                                  }
                                  setSheetState(() {
                                    stepError = null;
                                    step = 1;
                                  });
                                  return;
                                }
                                if (step == 1) {
                                  if (selected.isEmpty) {
                                    setSheetState(
                                      () => stepError =
                                          'Select at least one app.',
                                    );
                                    return;
                                  }
                                  setSheetState(() {
                                    stepError = null;
                                    step = 2;
                                  });
                                  return;
                                }
                                final name = nameCtrl.text.trim();
                                if (name.isEmpty || selected.isEmpty) {
                                  setSheetState(
                                    () => stepError =
                                        'Name and apps are required.',
                                  );
                                  return;
                                }
                                var mask = 0;
                                for (var d = 0; d < 7; d++) {
                                  if (selectedDays[d]) mask |= (1 << d);
                                }
                                if (mask == 0) mask = 127;
                                final id =
                                    existing?.id ??
                                    'grp_${DateTime.now().millisecondsSinceEpoch}';
                                final ok = await ref
                                    .read(vpnStateProvider.notifier)
                                    .saveGroup(
                                      VpnGroup(
                                        id: id,
                                        name: name,
                                        packages: selected.toList(),
                                        enabled: existing?.enabled ?? true,
                                        scheduleEnabled: scheduleEnabled,
                                        startMinute: startMin,
                                        endMinute: endMin,
                                        dailyLimitMinutes: dailyLimitMinutes,
                                        daysMask: mask,
                                        cutInternet: cutInternet,
                                      ),
                                    );
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                if (ok && cutInternet) {
                                  final vpn = ref
                                      .read(vpnStateProvider)
                                      .valueOrNull;
                                  if (vpn != null && !vpn.hasConsent) {
                                    await ref
                                        .read(vpnStateProvider.notifier)
                                        .requestConsent();
                                  }
                                }
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not save group (locked outside Invincible Window or one-way policy).',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Text(step < 2 ? 'Next' : 'Save Group'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
    } finally {
      nameCtrl.dispose();
    }
  }

  static String _fmtMin(int m) {
    final clamped = ((m % 1440) + 1440) % 1440;
    final h24 = clamped ~/ 60;
    final min = (clamped % 60).toString().padLeft(2, '0');
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:$min $period';
  }
}

class _WeekMapCard extends StatelessWidget {
  const _WeekMapCard({required this.groups});

  final List<VpnGroup> groups;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = groups.where((g) => g.enabled).toList();
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Week Map', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(
                '${enabled.length} active',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var dayIdx = 0; dayIdx < 7; dayIdx++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(
                      const [
                        'Monday',
                        'Tuesday',
                        'Wednesday',
                        'Thursday',
                        'Friday',
                        'Saturday',
                        'Sunday',
                      ][dayIdx],
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: SizedBox(
                      height: 10,
                      child: CustomPaint(
                        painter: _DayBarPainter(
                          groups: enabled
                              .where((g) => (g.daysMask & (1 << dayIdx)) != 0)
                              .toList(),
                          trackColor: colors.bgSurfaceAlt,
                          barColor: colors.accentLavender,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyGroupsCard extends StatelessWidget {
  const _EmptyGroupsCard({
    required this.isDark,
    required this.isEditable,
    required this.onCreate,
  });

  final bool isDark;
  final bool isEditable;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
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
            right: -12,
            bottom: -14,
            opacity: isDark ? 0.34 : 0.38,
            color: isDark ? colors.accentPeriwinkle : colors.textPrimary,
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
                  onPressed: onCreate,
                  icon: Icon(
                    isEditable ? Icons.add_rounded : Icons.lock_rounded,
                  ),
                  label: Text(isEditable ? 'Create First Group' : 'Locked'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupDoodleCard extends StatelessWidget {
  const _GroupDoodleCard({
    required this.group,
    required this.index,
    required this.appsByPkg,
    required this.isEditable,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final VpnGroup group;
  final int index;
  final Map<String, AppInfo> appsByPkg;
  final bool isEditable;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColors = [colors.cardPink, colors.cardPeriwinkle, colors.cardSky];
    final cardAccents = [
      colors.accentBlush,
      colors.accentPeriwinkle,
      colors.accentSky,
    ];
    final doodles = [
      DoodleKind.flower,
      DoodleKind.bunnyMushroom,
      DoodleKind.cloud,
    ];
    final cardBg = cardColors[index % cardColors.length];
    final cardAccent = cardAccents[index % cardAccents.length];
    final doodle = doodles[index % doodles.length];

    return GlassContainer(
      tintColor: cardBg,
      borderColor: isDark
          ? Colors.white.withValues(alpha: 0.16)
          : colors.borderSubtle,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isEditable ? onEdit : null,
          child: Stack(
            children: [
              DoodleBackground(
                kind: doodle,
                size: 98,
                right: -12,
                bottom: -14,
                opacity: isDark ? 0.34 : 0.38,
                color: isDark ? cardAccent : colors.textPrimary,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UsageRing(
                          progress: group.enabled ? 1.0 : 0.0,
                          size: 38,
                          strokeWidth: 4,
                          color: colors.accentLavender,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            group.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (group.dailyLimitMinutes > 0) ...[
                          Text(
                            '${group.dailyLimitMinutes}m limit',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                        if (isEditable)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            tooltip: 'Delete group',
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete group?'),
                                  content: Text(
                                    'Remove "${group.name}" and stop blocking its apps under this rule?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                onDelete();
                              }
                            },
                          ),
                        Switch(
                          value: group.enabled,
                          onChanged: isEditable ? onToggle : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        for (final pkg in group.packages.take(4))
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: AppIconBadge(
                              label: appsByPkg[pkg]?.appName ?? pkg,
                              iconBytes: appsByPkg[pkg]?.iconBytes,
                              size: 28,
                            ),
                          ),
                        if (group.packages.length > 4)
                          TimerChip(label: '+${group.packages.length - 4}'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        TimerChip(
                          label: !group.enabled
                              ? 'Paused'
                              : (group.scheduleEnabled
                                    ? '${RestrictionGroupsScreen._fmtMin(group.startMinute)} – ${RestrictionGroupsScreen._fmtMin(group.endMinute)}'
                                    : 'Always active'),
                        ),
                        if (group.cutInternet)
                          const TimerChip(label: 'Cuts internet'),
                      ],
                    ),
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

class _DayBarPainter extends CustomPainter {
  _DayBarPainter({
    required this.groups,
    required this.trackColor,
    required this.barColor,
  });

  final List<VpnGroup> groups;
  final Color trackColor;
  final Color barColor;

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()..color = trackColor;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(99),
    );
    canvas.drawRRect(rrect, trackPaint);

    final fillPaint = Paint()..color = barColor.withValues(alpha: 0.72);
    for (final g in groups) {
      if (!g.scheduleEnabled) {
        canvas.drawRRect(rrect, fillPaint);
        continue;
      }
      final s = g.startMinute / 1440.0;
      final e = g.endMinute / 1440.0;
      if (s < e) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(s * size.width, 0, e * size.width, size.height),
            const Radius.circular(99),
          ),
          fillPaint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(s * size.width, 0, size.width, size.height),
            const Radius.circular(99),
          ),
          fillPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(0, 0, e * size.width, size.height),
            const Radius.circular(99),
          ),
          fillPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DayBarPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor ||
      oldDelegate.barColor != barColor ||
      oldDelegate.groups != groups;
}

class _ScheduleRingPainter extends CustomPainter {
  _ScheduleRingPainter({
    required this.startMinute,
    required this.endMinute,
    required this.ringBg,
    required this.ringActive,
    required this.textColor,
  });

  final int startMinute;
  final int endMinute;
  final Color ringBg;
  final Color ringActive;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;
    final bgPaint = Paint()
      ..color = ringBg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawCircle(center, radius, bgPaint);

    final activePaint = Paint()
      ..color = ringActive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final startAngle = -math.pi / 2 + (startMinute / 1440.0) * 2 * math.pi;
    final spanMin = ((endMinute - startMinute) % 1440 + 1440) % 1440;
    final sweepAngle = ((spanMin == 0 ? 1440 : spanMin) / 1440.0) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      activePaint,
    );

    final tp = TextPainter(
      text: TextSpan(
        text:
            '${RestrictionGroupsScreen._fmtMin(startMinute)}\n${RestrictionGroupsScreen._fmtMin(endMinute)}',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ScheduleRingPainter oldDelegate) =>
      oldDelegate.startMinute != startMinute ||
      oldDelegate.endMinute != endMinute;
}
