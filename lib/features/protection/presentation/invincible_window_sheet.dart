import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';

/// Shows the redesigned Invincible Window configuration bottom sheet.
Future<void> showInvincibleWindowSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const InvincibleWindowSheet(),
  );
}

String formatMinuteOfDay(BuildContext context, int minuteOfDay) {
  final clamped = ((minuteOfDay % 1440) + 1440) % 1440;
  return TimeOfDay(
    hour: clamped ~/ 60,
    minute: clamped % 60,
  ).format(context);
}

class InvincibleWindowSheet extends ConsumerStatefulWidget {
  const InvincibleWindowSheet({super.key});

  @override
  ConsumerState<InvincibleWindowSheet> createState() =>
      _InvincibleWindowSheetState();
}

class _InvincibleWindowSheetState extends ConsumerState<InvincibleWindowSheet> {
  final _phraseCtrl = TextEditingController();
  TimeOfDay? _pickedTime;
  Timer? _ticker;
  String? _errorText;
  bool _saving = false;

  static const _presets = <int>[
    7 * 60, // 7:00 AM
    12 * 60, // 12:00 PM
    20 * 60, // 8:00 PM
    21 * 60, // 9:00 PM
  ];

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = ref.read(invincibleWindowProvider).valueOrNull;
      if (current != null && current.enabled && current.isOpen) {
        ref.read(invincibleWindowProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _phraseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final st = ref.watch(invincibleWindowProvider).valueOrNull;
    final enabled = st?.enabled ?? false;
    final isOpen = st?.isOpen ?? true;
    final canEdit = !enabled || isOpen;

    final currentMin = st?.windowStartMinute ?? 21 * 60;
    final activeTime =
        _pickedTime ?? TimeOfDay(hour: currentMin ~/ 60, minute: currentMin % 60);
    final activeMin = activeTime.hour * 60 + activeTime.minute;

    final mins = ((st?.remainingSeconds ?? 0) ~/ 60).toString().padLeft(2, '0');
    final secs = ((st?.remainingSeconds ?? 0) % 60).toString().padLeft(2, '0');
    final progress = isOpen
        ? ((st?.remainingSeconds ?? 0) / 600.0).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.hero),
          ),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.borderSubtle,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (enabled && !isOpen)
                          ? colors.cardPink
                          : colors.cardLavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      enabled
                          ? (isOpen
                                ? Icons.lock_open_rounded
                                : Icons.lock_rounded)
                          : Icons.timer_outlined,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invincible Window',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          !enabled
                              ? 'Setup mode · Not locked yet'
                              : (isOpen
                                    ? 'Open · $mins:$secs remaining'
                                    : 'Locked · Opens at ${formatMinuteOfDay(context, currentMin)}'),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (enabled && isOpen)
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 3,
                        color: colors.accentSky,
                        backgroundColor: colors.bgSurfaceAlt,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.bgSurfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Text(
                  !enabled
                      ? 'When you lock in, all rules can only be tightened during one daily 10-minute window. It never turns on automatically.'
                      : (isOpen
                            ? 'Your daily 10-minute window is open. Any time change you save now takes effect after 24 hours.'
                            : 'Configuration is read-only outside your daily 10-minute window. Unsaved drafts are discarded when it closes.'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              if (st != null && st.pendingStartMinute >= 0) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.cardSky.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: colors.accentSky),
                  ),
                  child: Text(
                    'Pending window time: ${formatMinuteOfDay(context, st.pendingStartMinute)} (activates after 24h)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (st != null && st.timezoneMismatch) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.cardPink.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: colors.cardPink),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Device timezone changed (${st.timezoneId}). Confirm inside a window to update.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      if (canEdit)
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () async {
                                  await ref
                                      .read(invincibleWindowProvider.notifier)
                                      .confirmTimezone('');
                                },
                          child: const Text('Sync'),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Daily 10-minute window start',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final preset in _presets)
                    ChoiceChip(
                      label: Text(formatMinuteOfDay(context, preset)),
                      selected: activeMin == preset,
                      onSelected: canEdit
                          ? (_) => setState(() {
                              _pickedTime = TimeOfDay(
                                hour: preset ~/ 60,
                                minute: preset % 60,
                              );
                            })
                          : null,
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.schedule_rounded, size: 16),
                    label: Text('Custom (${activeTime.format(context)})'),
                    onPressed: canEdit
                        ? () async {
                            final chosen = await showTimePicker(
                              context: context,
                              initialTime: activeTime,
                            );
                            if (chosen != null) {
                              setState(() => _pickedTime = chosen);
                            }
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notify when window opens'),
                subtitle: Text(
                  'Low-priority reminder for your 10-minute window',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                value: st?.notifyOnOpen ?? true,
                onChanged: canEdit
                    ? (val) => ref
                          .read(invincibleWindowProvider.notifier)
                          .setNotifyOnOpen(val)
                    : null,
              ),
              if (!enabled) ...[
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _phraseCtrl,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) {
                    if (_errorText != null) setState(() => _errorText = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'Type LOCK IN to confirm',
                    hintText: 'LOCK IN',
                    errorText: _errorText,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                  if (!enabled) ...[
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : () => _handleEnable(context, activeMin),
                        child: Text(_saving ? 'Saving...' : 'Lock In'),
                      ),
                    ),
                  ] else if (isOpen) ...[
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : () => _handleSchedule(context, activeMin),
                        child: Text(_saving ? 'Saving...' : 'Save Time'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleEnable(BuildContext context, int startMinute) async {
    if (_phraseCtrl.text.trim().toUpperCase() != 'LOCK IN') {
      setState(() => _errorText = 'Type LOCK IN exactly to enable.');
      return;
    }
    setState(() => _saving = true);
    final ok = await ref
        .read(invincibleWindowProvider.notifier)
        .enableMode(startMinute: startMinute, timezoneId: '', phrase: _phraseCtrl.text);
    if (!context.mounted) return;
    setState(() => _saving = false);
    if (ok) {
      final label = formatMinuteOfDay(context, startMinute);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invincible Mode locked in ($label daily).')),
      );
    } else {
      setState(() => _errorText = 'Could not enable Invincible Mode.');
    }
  }

  Future<void> _handleSchedule(BuildContext context, int startMinute) async {
    setState(() => _saving = true);
    final ok = await ref
        .read(invincibleWindowProvider.notifier)
        .scheduleWindowTime(startMinute);
    if (!context.mounted) return;
    setState(() => _saving = false);
    final label = formatMinuteOfDay(context, startMinute);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'New window ($label) will apply after 24h.'
              : 'Locked outside Invincible Window.',
        ),
      ),
    );
  }
}
