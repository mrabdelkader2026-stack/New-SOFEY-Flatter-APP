import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/settings/data/model_manager.dart';

SofeyTokens _t(BuildContext context) =>
    Theme.of(context).extension<SofeyTokens>()!;

/// Ambient hero: the selected embedded still (Sameh's supplied photo,
/// used as-is) under a readability scrim. No generated face.
class _AmbientHero extends StatelessWidget {
  const _AmbientHero({required this.background, this.height = 300});

  final SofeyBackground background;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            border: Border.all(color: t.accent.withValues(alpha: 0.65)),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(
                background.bytes,
                key: Key('together-background-${background.id}'),
                fit: BoxFit.cover,
                cacheWidth: 720,
              ),
              // Scrim so the name/scene text stays readable on any still.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC0B0F0A)],
                    stops: [0.45, 1.0],
                  ),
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
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                    Text(background.label,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13.5)),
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

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = _t(context);
    return Container(
      padding: EdgeInsets.all(t.cardPad),
      decoration: BoxDecoration(
        color: t.surface,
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
                    color: t.surface,
                    border: Border.all(color: t.accent, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text('S',
                      style: TextStyle(
                          color: t.accentText,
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
                      border: Border.all(color: t.accent),
                      color: t.surface,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Day',
                          icon: Icon(Icons.wb_sunny_outlined,
                              color: mode == ThemeMode.light
                                  ? t.accent
                                  : t.textMuted),
                          onPressed: () =>
                              sofeyThemeMode.value = ThemeMode.light,
                        ),
                        IconButton(
                          tooltip: 'Night',
                          icon: Icon(Icons.nightlight_outlined,
                              color: mode == ThemeMode.dark
                                  ? t.accent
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
            _AmbientHero(background: state.background),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: t.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('وأنا دايماً معاك يا صديقي',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                            color: t.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700)),
                    Text('Always with you, my friend…',
                        style: TextStyle(color: t.textMuted, fontSize: 13.5)),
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
            InkWell(
              borderRadius: BorderRadius.circular(t.radiusCard),
              onTap: () => showBackgroundAmbienceSelector(context),
              child: _GlassCard(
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
                        Icon(Icons.chevron_right, color: t.accent),
                      ],
                    ),
                    Text('${state.theme.label} · ${state.background.label}',
                        style: t.caption.copyWith(color: t.textMuted)),
                  ],
                ),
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
                  border: Border.all(color: t.accent),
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
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: t.accent,
                      ),
                      child: Icon(Icons.send, color: t.bg),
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
                  style:
                      t.caption.copyWith(color: t.textMuted, fontSize: 13.5)),
              const SizedBox(height: 14),
              _AmbientHero(background: state.background, height: 180),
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
                    Text('دافية وطبيعية',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                            color: t.accentText,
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
                        color: t.bg,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: t.accent),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sample reply · Warmth $warmthPct%',
                              style: TextStyle(
                                  color: t.accentText, fontSize: 12.5)),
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
                              style: TextStyle(
                                  color: t.text,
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
                            style:
                                TextStyle(color: t.textMuted, fontSize: 13.5),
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
                              hintStyle: t.caption.copyWith(color: t.textMuted),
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
            activeColor: t.accent,
            thumbColor: t.accentText,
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
              style: t.body
                  .copyWith(color: t.accentText, fontWeight: FontWeight.w700)),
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
                border: Border.all(color: t.border),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [t.surfaceAlt, t.bg],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.bg.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Your Daily Routine',
                        style: TextStyle(
                            color: t.text,
                            fontSize: 26,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 6),
                  Text('Small steps, deeper bonds',
                      style: TextStyle(
                          color: t.text.withValues(alpha: 0.8), fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _routineCard(
              context,
              icon: Icons.wb_sunny,
              iconColor: t.accent,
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
              iconColor: t.accent,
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
              iconColor: t.accentText,
              title: 'Learn Together',
              when: 'Weekly · Mon',
              desc: 'New topics, fun facts, and games',
              value: state.learnTogether,
              onChanged: (v) => state.setRoutine('learnTogether', v),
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
    final t = _t(context);
    return _GlassCard(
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
                    style: TextStyle(
                        color: t.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(when,
                    style: TextStyle(
                        color: t.accentText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600)),
                Text(desc,
                    style: TextStyle(color: t.textMuted, fontSize: 13.5)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: t.bg,
            activeTrackColor: t.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------- Background & Ambience

/// Select window for the colour theme and ambience scene. Selecting
/// applies immediately (the app rebuilds from [SofeyLocalState]) and
/// persists to the local-state JSON.
Future<void> showBackgroundAmbienceSelector(BuildContext context) {
  final t = _t(context);
  final state = SofeyLocalState.instance;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: t.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final tokens = _t(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Background & Ambience',
                    style: tokens.title.copyWith(color: tokens.text)),
                const SizedBox(height: 4),
                Text('Pick a colour theme and a scene. It applies right away.',
                    style: tokens.caption.copyWith(color: tokens.textMuted)),
                const SizedBox(height: 16),
                Text('COLOUR THEME',
                    style: tokens.section.copyWith(color: tokens.accentText)),
                const SizedBox(height: 8),
                for (final option in SofeyThemes.all)
                  ListTile(
                    key: Key('theme-option-${option.id.storageKey}'),
                    contentPadding: EdgeInsets.zero,
                    leading: _ThemeSwatches(tokens: option.tokens),
                    title: Text(option.label,
                        style: tokens.body.copyWith(
                            color: tokens.text, fontWeight: FontWeight.w700)),
                    subtitle: Text(option.description,
                        style:
                            tokens.caption.copyWith(color: tokens.textMuted)),
                    trailing: state.themeId == option.id
                        ? Icon(Icons.check_circle, color: tokens.accent)
                        : Icon(Icons.circle_outlined, color: tokens.textMuted),
                    selected: state.themeId == option.id,
                    onTap: () => state.setTheme(option.id),
                  ),
                const SizedBox(height: 16),
                Text('BACKGROUND',
                    style: tokens.section.copyWith(color: tokens.accentText)),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: SofeyBackgrounds.all.length,
                  itemBuilder: (context, i) {
                    final bg = SofeyBackgrounds.all[i];
                    final selected = state.backgroundId == bg.id;
                    return InkWell(
                      key: Key('background-option-${bg.id}'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => state.setBackground(bg.id),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(bg.bytes,
                                      fit: BoxFit.cover, cacheWidth: 240),
                                  if (selected)
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: tokens.accent, width: 3),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(Icons.check_circle,
                                          color: tokens.accent),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(bg.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.caption.copyWith(
                                  color: selected
                                      ? tokens.accentText
                                      : tokens.textMuted,
                                  fontSize: 11)),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _ThemeSwatches extends StatelessWidget {
  const _ThemeSwatches({required this.tokens});

  final SofeyTokens tokens;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Row(
        children: [
          for (final color in [tokens.bg, tokens.accent, tokens.text])
            Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: tokens.border),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Engine

/// Builds the [ModelManager] an Engine download runs through. Injectable
/// so widget tests can fake the download instead of fetching real GBs.
typedef EngineModelManagerFactory = ModelManager Function({
  required void Function(String tierId, double progress) onProgress,
});

class EngineScreen extends StatefulWidget {
  const EngineScreen({
    super.key,
    this.managerFactory,
    this.modelsDir,
  });

  final EngineModelManagerFactory? managerFactory;

  /// Test seam for the models directory; defaults to the same
  /// `getApplicationSupportDirectory()/models` Talk uses.
  final Future<Directory> Function()? modelsDir;

  @override
  State<EngineScreen> createState() => _EngineScreenState();
}

class _EngineScreenState extends State<EngineScreen> {
  Map<String, bool> _present = {};
  bool _checking = true;
  String? _downloadingTierId;
  double _downloadProgress = 0;
  String? _errorTierId;
  String? _error;
  ModelManager? _manager;

  @override
  void initState() {
    super.initState();
    sofeyEngineTabVisible.addListener(_onVisibilityChanged);
    _refresh();
  }

  @override
  void dispose() {
    sofeyEngineTabVisible.removeListener(_onVisibilityChanged);
    super.dispose();
  }

  /// The shell keeps this screen alive in an indexed stack, so initState
  /// alone goes stale after a download in Talk. Re-check presence every
  /// time the Engine tab becomes visible again.
  void _onVisibilityChanged() {
    if (sofeyEngineTabVisible.value) _refresh();
  }

  Future<Directory> _modelsDir() async {
    final override = widget.modelsDir;
    if (override != null) return override();
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/models');
  }

  Future<void> _refresh() async {
    try {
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
    } catch (_) {
      if (!mounted) return;
      setState(() => _checking = false);
    }
  }

  ModelManager _buildManager() {
    final factory = widget.managerFactory;
    if (factory != null) {
      return factory(onProgress: _onProgress);
    }
    return ModelManager(
      dio: Dio(),
      modelsDir: _modelsDir,
      // Same as Talk: no portable free-space API, so do not block on a
      // guess; a full disk fails the download loudly and is surfaced.
      freeSpaceBytes: () async => 32 * 1024 * 1024 * 1024,
      confirmMobileData: (_) async => true,
      onProgress: _onProgress,
      onActiveTierChanged: (_) async {},
    );
  }

  void _onProgress(String tierId, double ratio) {
    if (!mounted || tierId != _downloadingTierId) return;
    setState(() => _downloadProgress = ratio);
  }

  Future<void> _confirmAndDownload(ModelTier tier) async {
    if (_downloadingTierId != null || _present[tier.id] == true) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Download ${tier.label}?'),
        content: Text(
          'This downloads ${_size(tier)} to this phone, verified by '
          'checksum. Talk will use the same file. You can pause and '
          'resume it later.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Download')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _download(tier);
  }

  Future<void> _download(ModelTier tier) async {
    final manager = _buildManager();
    _manager = manager;
    setState(() {
      _downloadingTierId = tier.id;
      _downloadProgress = 0;
      _error = null;
      _errorTierId = null;
    });
    try {
      await manager.downloadTier(tier.id, onWifi: true);
    } on DownloadCancelled {
      _setError(tier.id, 'Download paused. Tap the row to resume.');
    } on ChecksumMismatch {
      _setError(tier.id,
          'The downloaded file was incomplete (checksum mismatch). Tap to try again.');
    } on InsufficientStorage {
      _setError(
          tier.id, 'Not enough free storage for the ${_size(tier)} model.');
    } catch (e) {
      _setError(tier.id, 'Download failed: ${_describe(e)}');
    } finally {
      if (mounted) {
        setState(() {
          _downloadingTierId = null;
          _manager = null;
        });
      }
      await _refresh();
    }
  }

  void _setError(String tierId, String message) {
    if (!mounted) return;
    setState(() {
      _errorTierId = tierId;
      _error = message;
    });
  }

  void _pauseDownload() => _manager?.pause();

  static String _describe(Object e) {
    if (e is DioException) {
      return switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          'network problem — check the connection and tap to resume.',
        _ => e.message ?? e.type.name,
      };
    }
    final text = e.toString();
    return text.startsWith('Bad state: ') ? text.substring(11) : text;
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
    final t = _t(context);
    final state = SofeyLocalState.instance;
    final anyPresent = _present.values.any((v) => v);
    return SafeArea(
      child: Container(
        key: const Key('engine-screen-bg'),
        color: t.bg,
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => ListView(
            padding: EdgeInsets.all(t.screenPad),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Engine & Privacy',
                            style: TextStyle(
                                color: t.accentText,
                                fontSize: 26,
                                fontWeight: FontWeight.w700)),
                        Text('Your data. Your choice.',
                            style:
                                TextStyle(color: t.textMuted, fontSize: 13.5)),
                      ],
                    ),
                  ),
                  Icon(Icons.verified_user_outlined, color: t.accent, size: 34),
                ],
              ),
              const SizedBox(height: 16),
              _engineCard(
                context,
                child: InkWell(
                  key: const Key('background-ambience-card'),
                  borderRadius: BorderRadius.circular(t.radiusCard),
                  onTap: () => showBackgroundAmbienceSelector(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Background & Ambience',
                                style: TextStyle(
                                    color: t.text,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(
                                '${state.theme.label} · ${state.background.label}',
                                style: TextStyle(
                                    color: t.textMuted, fontSize: 14)),
                          ],
                        ),
                      ),
                      _ThemeSwatches(tokens: state.theme.tokens),
                      Icon(Icons.chevron_right, color: t.accent),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _engineCard(
                context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('On-Device Model (GGUF)',
                        style: TextStyle(
                            color: t.text,
                            fontSize: 19,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      _checking
                          ? 'Checking this phone…'
                          : anyPresent
                              ? '● Model on this phone — runs locally'
                              : '○ No model downloaded yet — tap a row to download',
                      style: TextStyle(
                          color: anyPresent ? t.success : t.textMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    for (final tier in ModelManager.tiers.values)
                      _tierRow(context, tier),
                    const SizedBox(height: 4),
                    Text(
                      'RAM guard 6 GB+ recommended for the Balanced tier. '
                      'Sizes above are the real download sizes of the shipped GGUF files.',
                      style: TextStyle(color: t.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _engineCard(
                context,
                child: _linkRow(
                  context,
                  'Model & Performance',
                  'Balance: Fast · High quality',
                  () => _showEngineInfoSheet(
                    context,
                    title: 'Model & Performance',
                    body: 'Performance settings are not in this build yet. '
                        'The model tiers above are the real choice for now: '
                        'tap a tier to download it, and Sofey runs it '
                        'locally on this phone.',
                  ),
                  key: const Key('engine-model-performance-row'),
                ),
              ),
              const SizedBox(height: 12),
              _engineCard(
                context,
                child: _linkRow(
                  context,
                  'Voice & Speech',
                  'Warm & Natural · Arabic (ar-EG) — voice call joins next',
                  () => _showEngineInfoSheet(
                    context,
                    title: 'Voice & Speech',
                    body: 'Voice settings are not in this build yet, so '
                        'there is nothing to set here for now. This build '
                        'has typed Talk only; the voice call and its '
                        'settings join in the next round, and this row '
                        'will open them in place when they land.',
                  ),
                  key: const Key('engine-voice-speech-row'),
                ),
              ),
              const SizedBox(height: 12),
              _engineCard(
                context,
                child: _linkRow(context, 'Bridges (Optional)',
                    'Cloud / Device Bridge · Not connected', null),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _deleteLocalData,
                borderRadius: BorderRadius.circular(t.radiusCard),
                child: Container(
                  padding: EdgeInsets.all(t.cardPad),
                  decoration: BoxDecoration(
                    color: t.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(t.radiusCard),
                    border: Border.all(color: t.danger.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delete Local Data',
                          style: TextStyle(
                              color: t.danger,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      Text('Remove all local models, chats and memories.',
                          style: TextStyle(color: t.textMuted, fontSize: 13.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tierRow(BuildContext context, ModelTier tier) {
    final t = _t(context);
    final installed = _present[tier.id] == true;
    final downloading = _downloadingTierId == tier.id;
    final busyElsewhere = _downloadingTierId != null && !downloading;
    final pct = (_downloadProgress * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        key: Key('engine-tier-${tier.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: installed || downloading || busyElsewhere
            ? null
            : () => _confirmAndDownload(tier),
        child: Opacity(
          opacity: busyElsewhere ? 0.45 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${tier.label} · ${tier.quant}',
                        style: TextStyle(
                            color: t.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(_size(tier),
                        style: TextStyle(color: t.textMuted, fontSize: 13.5)),
                    const SizedBox(width: 8),
                    if (installed) ...[
                      Icon(Icons.check_circle, size: 18, color: t.success),
                      const SizedBox(width: 4),
                      Text('Installed',
                          style: TextStyle(color: t.success, fontSize: 13)),
                    ] else if (downloading)
                      IconButton(
                        key: Key('engine-tier-${tier.id}-pause'),
                        tooltip: 'Pause download',
                        icon: Icon(Icons.pause_circle_outline,
                            size: 22, color: t.accent),
                        onPressed: _pauseDownload,
                      )
                    else
                      Icon(Icons.download_outlined, size: 18, color: t.accent),
                  ],
                ),
                if (downloading) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: _downloadProgress == 0 ? null : _downloadProgress,
                    backgroundColor: t.surfaceAlt,
                    color: t.accent,
                  ),
                  const SizedBox(height: 4),
                  Text('Downloading $pct% — tap pause to stop and resume later',
                      style: TextStyle(color: t.textMuted, fontSize: 13)),
                ],
                if (!installed && !downloading && _errorTierId == tier.id)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_error!,
                        style: TextStyle(color: t.danger, fontSize: 13)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _engineCard(BuildContext context, {required Widget child}) {
    final t = _t(context);
    return Container(
      padding: EdgeInsets.all(t.cardPad),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radiusCard),
        border: Border.all(color: t.border),
      ),
      child: child,
    );
  }

  /// In-place sheet for Engine rows whose settings do not exist yet.
  /// These rows must never navigate away (the Voice & Speech row used
  /// to send Sameh to Talk); they say plainly what is not built yet.
  Future<void> _showEngineInfoSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    final t = _t(context);
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: t.title.copyWith(color: t.text)),
              const SizedBox(height: 8),
              Text(body, style: t.body.copyWith(color: t.textMuted)),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linkRow(
      BuildContext context, String title, String subtitle, VoidCallback? onTap,
      {Key? key}) {
    final t = _t(context);
    return InkWell(
      key: key,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: t.accentText,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(subtitle, style: TextStyle(color: t.text, fontSize: 14)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: t.textMuted),
        ],
      ),
    );
  }
}
