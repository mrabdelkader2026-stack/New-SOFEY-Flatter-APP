import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/settings/data/model_manager.dart';

SofeyTokens _t(BuildContext context) =>
    Theme.of(context).extension<SofeyTokens>()!;

/// Ambient hero: layered navy gradient + gold halo ring. No generated face,
/// no portrait dependency — the scene assets land in a later pass.
class _AmbientHero extends StatelessWidget {
  const _AmbientHero({required this.ambience, this.height = 210});

  final String ambience;
  final double height;

  @override
  Widget build(BuildContext context) {
    final warm = ambience == 'Candlelit Loft';
    return RepaintBoundary(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: SofeyPalette.gold.withValues(alpha: 0.65)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: warm
                ? const [Color(0xFF2A1E3F), SofeyPalette.navyMid, Color(0xFF3A2418)]
                : const [SofeyPalette.navyMid, SofeyPalette.deepNavy, Color(0xFF1E2A5C)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 28,
              top: 24,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: SofeyPalette.gold, width: 2),
                  color: SofeyPalette.gold.withValues(alpha: 0.14),
                ),
                child: const Icon(Icons.favorite,
                    color: SofeyPalette.goldLight, size: 34),
              ),
            ),
            Positioned(
              left: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sofey',
                      style: TextStyle(
                          color: SofeyPalette.cream,
                          fontSize: 26,
                          fontWeight: FontWeight.w700)),
                  Text(ambience,
                      style: TextStyle(
                          color: SofeyPalette.cream.withValues(alpha: 0.75),
                          fontSize: 13.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, this.color});
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    return Container(
      padding: EdgeInsets.all(t.cardPad),
      decoration: BoxDecoration(
        color: color ?? t.surface,
        borderRadius: BorderRadius.circular(t.radiusCard),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------- Together

class TogetherScreen extends StatelessWidget {
  const TogetherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    final state = SofeyLocalState.instance;
    return SafeArea(
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView(
          padding: EdgeInsets.all(t.screenPad),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SofeyPalette.navyGlass,
                    border: Border.all(color: SofeyPalette.gold, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Text('S',
                      style: TextStyle(
                          color: SofeyPalette.goldLight,
                          fontSize: 24,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sofey',
                          style: t.title.copyWith(color: t.text, fontSize: 26)),
                      Text('Your companion',
                          style: t.caption
                              .copyWith(color: t.textMuted, fontSize: 13.5)),
                    ],
                  ),
                ),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: sofeyThemeMode,
                  builder: (context, mode, _) => Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: SofeyPalette.gold),
                      color: t.surface,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Day',
                          icon: Icon(Icons.wb_sunny_outlined,
                              color: mode == ThemeMode.light
                                  ? SofeyPalette.gold
                                  : t.textMuted),
                          onPressed: () =>
                              sofeyThemeMode.value = ThemeMode.light,
                        ),
                        IconButton(
                          tooltip: 'Night',
                          icon: Icon(Icons.nightlight_outlined,
                              color: mode == ThemeMode.dark
                                  ? SofeyPalette.gold
                                  : t.textMuted),
                          onPressed: () =>
                              sofeyThemeMode.value = ThemeMode.dark,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _AmbientHero(ambience: state.ambience),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SofeyPalette.indigo,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('وأنا دايماً معاك يا صديقي',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700)),
                    Text('Always with you, my friend…',
                        style: TextStyle(color: Colors.white70, fontSize: 13.5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: t.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('النهاردة كان يوم جميل عشان إنت هنا',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                            color: t.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700)),
                    Text('Today was special, just for always being here…',
                        style: TextStyle(color: t.textMuted, fontSize: 13.5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Background & Ambience',
                            style: t.body.copyWith(
                                color: t.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w700)),
                      ),
                      Icon(Icons.chevron_right, color: SofeyPalette.gold),
                    ],
                  ),
                  Text('Relax · ${state.ambience}',
                      style: t.caption.copyWith(color: t.textMuted)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final name in const [
                        'Candlelit Loft',
                        'Dancing Together',
                        'Starlit Terrace',
                      ])
                        ChoiceChip(
                          label: Text(name),
                          selected: state.ambience == name,
                          onSelected: (_) => state.setAmbience(name),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(23),
              onTap: () => context.go('/talk'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: SofeyPalette.gold),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add, color: t.textMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Message Sofey…',
                          style: t.body.copyWith(color: t.textMuted)),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: SofeyPalette.indigo,
                      ),
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------- Her

class HerScreen extends StatelessWidget {
  const HerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    final state = SofeyLocalState.instance;
    final memoryController = TextEditingController();
    return SafeArea(
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final warmthPct = (state.warmth * 100).round();
          return ListView(
            padding: EdgeInsets.all(t.screenPad),
            children: [
              Text('Her', style: t.title.copyWith(color: t.text, fontSize: 26)),
              Text('Sofey · your companion',
                  style: t.caption.copyWith(color: t.textMuted, fontSize: 13.5)),
              const SizedBox(height: 14),
              _AmbientHero(ambience: state.ambience, height: 180),
              const SizedBox(height: 14),
              _GlassCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Warm & Natural',
                              style: t.body.copyWith(
                                  color: t.text,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          Text('Egyptian Arabic · ar-EG voice',
                              style: t.caption.copyWith(color: t.textMuted)),
                        ],
                      ),
                    ),
                    const Text('دافية وطبيعية',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                            color: SofeyPalette.goldLight,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personality',
                        style: t.body.copyWith(
                            color: t.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    _slider(context, 'Warmth', state.warmth,
                        (v) => state.setSlider('warmth', v)),
                    _slider(context, 'Curiosity', state.curiosity,
                        (v) => state.setSlider('curiosity', v)),
                    _slider(context, 'Encouragement', state.encouragement,
                        (v) => state.setSlider('encouragement', v)),
                    _slider(context, 'Playfulness', state.playfulness,
                        (v) => state.setSlider('playfulness', v)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: SofeyPalette.deepNavy,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: SofeyPalette.gold),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sample reply · Warmth $warmthPct%',
                              style: const TextStyle(
                                  color: SofeyPalette.goldLight, fontSize: 12.5)),
                          const SizedBox(height: 4),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              state.warmth > 0.66
                                  ? 'أهلاً يا سامح، وحشتني قوي'
                                  : state.warmth > 0.33
                                      ? 'أهلاً بيك، عامل إيه النهاردة؟'
                                      : 'أهلاً. تحب نتكلم في إيه؟',
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                  color: SofeyPalette.cream,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            state.warmth > 0.66
                                ? '“Hey Sameh, I missed you so much.”'
                                : state.warmth > 0.33
                                    ? '“Hey, how are you today?”'
                                    : '“Hello. What shall we talk about?”',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _GlassCard(
                child: Column(
                  children: [
                    _row(context, 'Mood', 'Calm · candlelit'),
                    _row(context, 'Memory', 'On-device by default'),
                    _row(context, 'Language', 'Masri + English captions'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Memories',
                        style: t.body.copyWith(
                            color: t.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    Text(
                      'Stored on this phone by default. Delete any item, any time.',
                      style: t.caption.copyWith(color: t.textMuted),
                    ),
                    const SizedBox(height: 10),
                    if (state.memories.isEmpty)
                      Text('No memories yet — add one below.',
                          style: t.caption.copyWith(color: t.textMuted))
                    else
                      for (var i = 0; i < state.memories.length; i++)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(state.memories[i],
                              style: t.body.copyWith(color: t.text)),
                          trailing: IconButton(
                            tooltip: 'Delete memory',
                            icon: Icon(Icons.delete_outline, color: t.danger),
                            onPressed: () => state.deleteMemoryAt(i),
                          ),
                        ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: memoryController,
                            style: t.body.copyWith(color: t.text),
                            decoration: InputDecoration(
                              hintText: 'Something Sofey should remember…',
                              hintStyle:
                                  t.caption.copyWith(color: t.textMuted),
                              filled: true,
                              fillColor: t.surfaceAlt,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide(color: t.border),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Add memory',
                          onPressed: () {
                            state.addMemory(memoryController.text);
                            memoryController.clear();
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _slider(BuildContext context, String label, double value,
      ValueChanged<double> onChanged) {
    final t = _t(context);
    return Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(label, style: t.body.copyWith(color: t.text)),
        ),
        Expanded(
          child: Slider(
            value: value,
            activeColor: SofeyPalette.gold,
            thumbColor: SofeyPalette.goldLight,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final t = _t(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label,
              style: t.body.copyWith(
                  color: SofeyPalette.goldLight,
                  fontWeight: FontWeight.w700)),
          const Spacer(),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: t.body.copyWith(color: t.text)),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- Routine

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    final state = SofeyLocalState.instance;
    return SafeArea(
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView(
          padding: EdgeInsets.all(t.screenPad),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [SofeyPalette.navyMid, SofeyPalette.deepNavy],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: SofeyPalette.deepNavy.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Your Daily Routine',
                        style: TextStyle(
                            color: SofeyPalette.cream,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 6),
                  Text('Small steps, deeper bonds',
                      style: TextStyle(
                          color: SofeyPalette.cream.withValues(alpha: 0.8),
                          fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _routineCard(
              context,
              icon: Icons.wb_sunny,
              iconColor: SofeyPalette.gold,
              title: 'Morning Chat',
              when: '8:00 AM · Daily',
              desc: 'Motivational talk & plan your day',
              value: state.morningChat,
              onChanged: (v) => state.setRoutine('morningChat', v),
            ),
            const SizedBox(height: 12),
            _routineCard(
              context,
              icon: Icons.favorite,
              iconColor: SofeyPalette.gold,
              title: 'Evening Relax',
              when: '9:00 PM · Daily',
              desc: 'Calm talk & cozy ambience',
              value: state.eveningRelax,
              onChanged: (v) => state.setRoutine('eveningRelax', v),
            ),
            const SizedBox(height: 12),
            _routineCard(
              context,
              icon: Icons.star,
              iconColor: SofeyPalette.indigo,
              title: 'Learn Together',
              when: 'Weekly · Mon',
              desc: 'New topics, fun facts, and games',
              value: state.learnTogether,
              onChanged: (v) => state.setRoutine('learnTogether', v),
            ),
            const SizedBox(height: 12),
            _GlassCard(
              color: SofeyPalette.engineSurface,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Talk',
                            style: TextStyle(
                                color: SofeyPalette.indigo,
                                fontSize: 20,
                                fontWeight: FontWeight.w700)),
                        const Text(
                          'Have a free conversation with Sofey right now.',
                          style: TextStyle(
                              color: Color(0xFF181C30), fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final h in const [
                              10.0, 18.0, 26.0, 14.0, 30.0, 20.0, 12.0, 24.0,
                              16.0, 28.0, 18.0, 10.0,
                            ])
                              Container(
                                width: 4,
                                height: h,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: SofeyPalette.indigo
                                      .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => context.go('/talk'),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: SofeyPalette.indigo,
                      ),
                      child: const Icon(Icons.mic,
                          color: Colors.white, size: 34),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Routine reminders are saved on this phone; notifications join in a later pass.',
              style: t.caption.copyWith(color: t.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _routineCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String when,
    required String desc,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _GlassCard(
      color: SofeyPalette.engineSurface,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.22),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Color(0xFF181C30),
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(when,
                    style: const TextStyle(
                        color: SofeyPalette.indigo,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600)),
                Text(desc,
                    style: const TextStyle(
                        color: Color(0xFF646C87), fontSize: 13.5)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: SofeyPalette.gold,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Engine

class EngineScreen extends StatefulWidget {
  const EngineScreen({super.key});

  @override
  State<EngineScreen> createState() => _EngineScreenState();
}

class _EngineScreenState extends State<EngineScreen> {
  Map<String, bool> _present = {};
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<Directory> _modelsDir() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/models');
  }

  Future<void> _refresh() async {
    final dir = await _modelsDir();
    final present = <String, bool>{};
    for (final tier in ModelManager.tiers.values) {
      present[tier.id] = await File('${dir.path}/${tier.id}.gguf').exists();
    }
    if (!mounted) return;
    setState(() {
      _present = present;
      _checking = false;
    });
  }

  Future<void> _deleteLocalData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete local data?'),
        content: const Text(
            'This removes downloaded models, memories, routine choices and personality settings from this phone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final dir = await _modelsDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
    await SofeyLocalState.instance.clearAll();
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local data deleted from this phone.')),
    );
  }

  static String _size(ModelTier tier) {
    final mb = tier.bytes / (1024 * 1024);
    return mb >= 1024
        ? '${(mb / 1024).toStringAsFixed(1)} GB'
        : '${mb.round()} MB';
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF181C30);
    const muted = Color(0xFF646C87);
    return SafeArea(
      child: Container(
        color: SofeyPalette.engineSurface,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Engine & Privacy',
                          style: TextStyle(
                              color: SofeyPalette.indigo,
                              fontSize: 26,
                              fontWeight: FontWeight.w700)),
                      Text('Your data. Your choice.',
                          style: TextStyle(color: muted, fontSize: 13.5)),
                    ],
                  ),
                ),
                Icon(Icons.verified_user_outlined,
                    color: SofeyPalette.indigo, size: 34),
              ],
            ),
            const SizedBox(height: 16),
            _engineCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('On-Device Model (GGUF)',
                      style: TextStyle(
                          color: ink, fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    _checking
                        ? 'Checking this phone…'
                        : _present.values.any((v) => v)
                            ? '● Model on this phone — runs locally'
                            : '○ No model downloaded yet — Talk can fetch one',
                    style: TextStyle(
                        color: _present.values.any((v) => v)
                            ? const Color(0xFF16A34A)
                            : muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  for (final tier in ModelManager.tiers.values) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${tier.label} · ${tier.quant}',
                            style: const TextStyle(
                                color: ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(_size(tier),
                            style: const TextStyle(color: muted, fontSize: 13.5)),
                        const SizedBox(width: 8),
                        Icon(
                          _present[tier.id] == true
                              ? Icons.check_circle
                              : Icons.download_outlined,
                          size: 18,
                          color: _present[tier.id] == true
                              ? const Color(0xFF16A34A)
                              : muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  const Text(
                    'RAM guard 6 GB+ recommended for the Balanced tier. '
                    'Sizes above are the real download sizes of the shipped GGUF files.',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _engineCard(
              child: _linkRow('Model & Performance',
                  'Balance: Fast · High quality', () => context.go('/talk')),
            ),
            const SizedBox(height: 12),
            _engineCard(
              child: _linkRow('Voice & Speech',
                  'Warm & Natural · Arabic (ar-EG) — voice call joins next',
                  () => context.go('/talk')),
            ),
            const SizedBox(height: 12),
            _engineCard(
              child: _linkRow('Bridges (Optional)',
                  'Cloud / Device Bridge · Not connected', null),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _deleteLocalData,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF3C2C2)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delete Local Data',
                        style: TextStyle(
                            color: Color(0xFFDC2626),
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    Text('Remove all local models, chats and memories.',
                        style: TextStyle(color: Color(0xFF9A5B5B), fontSize: 13.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _engineCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E6F2)),
      ),
      child: child,
    );
  }

  Widget _linkRow(String title, String subtitle, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: SofeyPalette.indigo,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Color(0xFF181C30), fontSize: 14)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF646C87)),
        ],
      ),
    );
  }
}
