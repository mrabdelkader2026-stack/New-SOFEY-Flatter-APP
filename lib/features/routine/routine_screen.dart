import 'package:flutter/material.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Routine: what Sofey would do with the day.
///
/// The switches are real — they save on this phone and come back. Nothing
/// runs yet: no schedule fires and no reminder is delivered, and the screen
/// says so rather than pretending.
class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  static String _today(DateTime now) =>
      '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    final today = _today(DateTime.now());
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => SofeyScreen(
        children: [
          const SizedBox(height: 4),
          Text('Routine', style: SofeyLook.display),
          const SizedBox(height: 4),
          Text('$today · gently paced', style: SofeyLook.caption),
          const SizedBox(height: 12),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SofeyPendingPortrait(),
          ),
          const SizedBox(height: 18),
          const SofeySectionLabel('Next up'),
          const SizedBox(height: 8),
          _ScheduledCard(
            key: const Key('routine-morning'),
            eyebrow: 'Scheduled · repeats',
            title: 'Morning boost',
            when: 'Tomorrow · 8:00 AM · 3 min',
            value: state.morningChat,
            onChanged: (v) => state.setRoutine('morningChat', v),
            onEdit: () => _editRoutine(context, 'Morning boost',
                'Every day · 8:00 AM · 3 minutes', state.morningChat,
                (v) => state.setRoutine('morningChat', v)),
            onStart: () => _explain(context, 'Start now'),
          ),
          const SizedBox(height: 18),
          const SofeySectionLabel('Later today'),
          const SizedBox(height: 8),
          _ScheduledCard(
            key: const Key('routine-evening'),
            title: 'Evening wind down',
            when: '10:00 PM · 5 min · reminder on',
            value: state.eveningRelax,
            onChanged: (v) => state.setRoutine('eveningRelax', v),
            onEdit: () => _editRoutine(context, 'Evening wind down',
                'Every day · 10:00 PM · 5 minutes', state.eveningRelax,
                (v) => state.setRoutine('eveningRelax', v)),
            trailingNote: 'Scheduled',
          ),
          const SizedBox(height: 18),
          const SofeySectionLabel('Anytime · starts only when tapped'),
          const SizedBox(height: 8),
          SofeyCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                _AnytimeRow(
                  title: 'Focus flow',
                  subtitle: '25 min · no schedule',
                  onStart: () => _explain(context, 'Focus flow'),
                ),
                const Divider(height: 1, color: SofeyLook.border),
                _AnytimeRow(
                  title: 'Quiet reset',
                  subtitle: '4 min · breathing · no reminders',
                  onStart: () => _explain(context, 'Quiet reset'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SofeyOutlineButton(
            key: const Key('routine-add'),
            label: '+ Add a routine',
            onTap: () => _explain(context, 'Add a routine'),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              'Scheduled routines run only when their switch is on.',
              textAlign: TextAlign.center,
              style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
            ),
          ),
        ],
      ),
    );
  }

  void _explain(BuildContext context, String what) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(what, style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Routines do not run in this build yet — nothing is scheduled '
                'and no reminder is delivered. The switches save your choices '
                'on this phone, so the routine work has somewhere to start.',
                style: SofeyLook.body.copyWith(color: SofeyLook.muted),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SofeyPill(
                  label: 'Got it',
                  dense: true,
                  onTap: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editRoutine(
    BuildContext context,
    String title,
    String when,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setSheetState) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SofeyLook.h2),
                const SizedBox(height: 4),
                Text(when, style: SofeyLook.caption),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text('Switched on', style: SofeyLook.body),
                    ),
                    Switch(
                      value: value,
                      activeThumbColor: SofeyLook.bgBottom,
                      activeTrackColor: SofeyLook.gold,
                      onChanged: (v) {
                        onChanged(v);
                        setSheetState(() => value = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Changing the time or the length is not in this build yet.',
                  style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduledCard extends StatelessWidget {
  const _ScheduledCard({
    super.key,
    required this.title,
    required this.when,
    required this.value,
    required this.onChanged,
    required this.onEdit,
    this.eyebrow,
    this.onStart,
    this.trailingNote,
  });

  final String title;
  final String when;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onEdit;
  final String? eyebrow;
  final VoidCallback? onStart;
  final String? trailingNote;

  @override
  Widget build(BuildContext context) {
    return SofeyCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) ...[
                      Text(eyebrow!.toUpperCase(), style: SofeyLook.goldLabel),
                      const SizedBox(height: 6),
                    ],
                    Text(title, style: SofeyLook.h2),
                    const SizedBox(height: 4),
                    Text(when, style: SofeyLook.caption),
                  ],
                ),
              ),
              Switch(
                value: value,
                activeThumbColor: SofeyLook.bgBottom,
                activeTrackColor: SofeyLook.gold,
                onChanged: onChanged,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: SofeyLook.border),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    onTap: onEdit,
                    child: Text(
                      'Edit routine',
                      style: SofeyLook.body.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: SofeyLook.muted,
                      ),
                    ),
                  ),
                ),
              ),
              if (onStart != null)
                SofeyOutlineButton(
                  label: 'Start now',
                  dense: true,
                  color: SofeyLook.text,
                  onTap: onStart,
                )
              else if (trailingNote != null)
                Text(trailingNote!, style: SofeyLook.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnytimeRow extends StatelessWidget {
  const _AnytimeRow({
    required this.title,
    required this.subtitle,
    required this.onStart,
  });

  final String title;
  final String subtitle;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SofeyLook.cardTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: SofeyLook.caption),
              ],
            ),
          ),
          SofeyOutlineButton(
            label: 'Start',
            dense: true,
            color: SofeyLook.text,
            onTap: onStart,
          ),
        ],
      ),
    );
  }
}
