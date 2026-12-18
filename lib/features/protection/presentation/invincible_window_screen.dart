import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/core/utils/time_format.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/protection/application/invincible_window_controller.dart';
import 'package:studyhelper/features/protection/presentation/invincible_window_sheet.dart';
import 'package:studyhelper/shared/widgets/doodle_background.dart';

class InvincibleWindowScreen extends ConsumerStatefulWidget {
  const InvincibleWindowScreen({super.key});

  @override
  ConsumerState<InvincibleWindowScreen> createState() =>
      _InvincibleWindowScreenState();
}

class _InvincibleWindowScreenState
    extends ConsumerState<InvincibleWindowScreen> {
  Timer? _ticker;
  List<SessionUndoItem> _undos = const [];
  List<PendingRemovalItem> _removals = const [];
  final _phraseCtrl = TextEditingController();
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadExtras();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final st = ref.read(invincibleWindowProvider).valueOrNull;
      if (st != null && st.enabled && st.isOpen) {
        ref.read(invincibleWindowProvider.notifier).refresh();
      }
    });
  }

  Future<void> _loadExtras() async {
    try {
      final api = ref.read(hostApiProvider);
      final undos = await api.getSessionUndos();
      final removals = await api.getPendingRemovals();
      if (mounted) {
        setState(() {
          _undos = undos;
          _removals = removals;
        });
      }
    } catch (_) {
      // Ignore when running under minimal test stubs.
    }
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
    final startMin = st?.windowStartMinute ?? 21 * 60;
    final mins = ((st?.remainingSeconds ?? 0) ~/ 60).toString().padLeft(2, '0');
    final secs = ((st?.remainingSeconds ?? 0) % 60).toString().padLeft(2, '0');
    final now = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    final opensLabel = formatMinuteOfDay(context, startMin);

    final statusTitle = !enabled
        ? 'Setup Mode · Unlocked'
        : (isOpen ? 'Open · $mins:$secs left' : 'Locked · Opens $opensLabel');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invincible Window'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xxxl,
          ),
          children: [
            Semantics(
              label: '24-hour Invincible Window dial. $statusTitle',
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadii.hero),
                  border: Border.all(
                    color: isOpen && enabled
                        ? colors.accentSky
                        : colors.borderSubtle,
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(220, 220),
                            painter: _InvincibleDialPainter(
                              windowStartMinute: startMin,
                              nowMinute: nowMin,
                              arcColor: (enabled && !isOpen)
                                  ? colors.accentBlush
                                  : colors.accentSky,
                              trackColor: colors.borderSubtle,
                              nowColor: colors.textPrimary,
                              labelColor: colors.textSecondary,
                            ),
                          ),
                          MascotSvg(
                            variant: (enabled && !isOpen)
                                ? MascotVariant.dragonSleeping
                                : MascotVariant.dragonGuarding,
                            size: 112,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      statusTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      !enabled
                          ? 'Free editing until you choose a daily 10-minute window and lock in.'
                          : (isOpen
                                ? 'Daily 10-minute window is open. Drafts discard when it closes.'
                                : 'All rule changes wait until your next 10-minute window at $opensLabel.'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    if (st != null && st.pendingStartMinute >= 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.cardSky.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          '${formatMinuteOfDay(context, st.pendingStartMinute)} from tomorrow',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: canEdit
                                ? () => _pickWindowTime(
                                    context,
                                    startMin,
                                    enabled,
                                  )
                                : null,
                            icon: const Icon(Icons.schedule_rounded),
                            label: Text('Edit time ($opensLabel)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Notify when window opens'),
                      value: st?.notifyOnOpen ?? true,
                      onChanged: canEdit
                          ? (v) => ref
                                .read(invincibleWindowProvider.notifier)
                                .setNotifyOnOpen(v)
                          : null,
                    ),
                    if (!enabled) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _phraseCtrl,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (_) {
                          if (_errorText != null) {
                            setState(() => _errorText = null);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Type LOCK IN to enable',
                          hintText: 'LOCK IN',
                          errorText: _errorText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saving
                              ? null
                              : () => _enableMode(context, startMin),
                          child: Text(_saving ? 'Locking in...' : 'Lock In'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _InfoCard(
              title: 'Session Undo',
              subtitle: _undos.isEmpty
                  ? 'No changes made in this window session yet.'
                  : null,
              colors: colors,
              children: [
                for (final u in _undos)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(u.label),
                    trailing: canEdit && enabled
                        ? TextButton(
                            onPressed: () async {
                              await ref
                                  .read(hostApiProvider)
                                  .undoSessionChange(u.id);
                              await _loadExtras();
                            },
                            child: const Text('Undo'),
                          )
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _InfoCard(
              title: 'Pending Removals (30-day)',
              subtitle: _removals.isEmpty
                  ? 'No pending 30-day removal requests.'
                  : null,
              colors: colors,
              children: [
                for (final r in _removals)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.label),
                    subtitle: Text(
                      r.matured
                          ? 'Ready in next window'
                          : '${(r.remainingSeconds / 86400).ceil()} days left',
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        await ref
                            .read(hostApiProvider)
                            .cancelRemovalRequest(r.id);
                        await _loadExtras();
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _InfoCard(
              title: "What's Locked Right Now",
              subtitle:
                  'App timers, launch limits, active periods, restriction groups, '
                  'Anti-Doom limits, Overnight schedule, Internet Block rules, '
                  'NSFW filter, Protection Mode, and backup restore.',
              colors: colors,
              children: const [],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickWindowTime(
    BuildContext context,
    int currentMin,
    bool enabled,
  ) async {
    final chosen = await showTimePicker12h(
      context: context,
      initialTime: TimeOfDay(hour: currentMin ~/ 60, minute: currentMin % 60),
    );
    if (chosen == null || !context.mounted) return;
    final mins = chosen.hour * 60 + chosen.minute;
    final ok = await ref
        .read(invincibleWindowProvider.notifier)
        .scheduleWindowTime(mins);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (enabled
                    ? 'New window (${formatTimeOfDay12h(chosen)}) applies after 24h.'
                    : 'Window time set to ${formatTimeOfDay12h(chosen)}.')
              : 'Locked outside Invincible Window.',
        ),
      ),
    );
  }

  Future<void> _enableMode(BuildContext context, int startMin) async {
    if (_phraseCtrl.text.trim().toUpperCase() != 'LOCK IN') {
      setState(() => _errorText = 'Type LOCK IN exactly to enable.');
      return;
    }
    setState(() => _saving = true);
    final ok = await ref
        .read(invincibleWindowProvider.notifier)
        .enableMode(
          startMinute: startMin,
          timezoneId: '',
          phrase: _phraseCtrl.text,
        );
    if (!context.mounted) return;
    setState(() => _saving = false);
    if (!ok) {
      setState(() => _errorText = 'Could not enable Invincible Mode.');
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    this.subtitle,
    required this.colors,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final AppColors colors;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textSecondary),
            ),
          ],
          ...children,
        ],
      ),
    );
  }
}

class _InvincibleDialPainter extends CustomPainter {
  _InvincibleDialPainter({
    required this.windowStartMinute,
    required this.nowMinute,
    required this.arcColor,
    required this.trackColor,
    required this.nowColor,
    required this.labelColor,
  });

  final int windowStartMinute;
  final int nowMinute;
  final Color arcColor;
  final Color trackColor;
  final Color nowColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, trackPaint);

    // 10-minute window arc on 24h dial (minimum visible sweep of 8 degrees).
    final startAngle =
        -math.pi / 2 + (windowStartMinute / 1440.0) * 2 * math.pi;
    final sweepAngle = math.max((10 / 1440.0) * 2 * math.pi, 0.14);
    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Live "now" dot on the ring.
    final nowAngle = -math.pi / 2 + (nowMinute / 1440.0) * 2 * math.pi;
    final nowPos = Offset(
      center.dx + radius * math.cos(nowAngle),
      center.dy + radius * math.sin(nowAngle),
    );
    canvas.drawCircle(nowPos, 5.5, Paint()..color = nowColor);
  }

  @override
  bool shouldRepaint(covariant _InvincibleDialPainter old) {
    return old.windowStartMinute != windowStartMinute ||
        old.nowMinute != nowMinute ||
        old.arcColor != arcColor;
  }
}
