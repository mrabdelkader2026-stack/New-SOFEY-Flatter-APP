import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/settings/data/engine_prefs.dart';
import 'package:sofey/features/settings/data/imported_models.dart';
import 'package:sofey/features/settings/data/online_budget.dart';
import 'package:sofey/features/settings/data/providers.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Settings: the page the Capacitor app had, rebuilt in Flutter.
///
/// Stage one of the port: the four colour themes, day and night, the scenes,
/// engine routing, the online providers with their keys, the online guard, the
/// CPU thread preference and importing a model from the phone.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _prefs = EnginePrefs.instance;
  final _providers = ProviderStore.instance;
  final _budget = OnlineBudget.instance;
  final _imported = ImportedModelStore.instance;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _prefs.load();
    _providers.load();
    _budget.load();
    _imported.load();
    for (final l in [_prefs, _providers, _budget, _imported]) {
      l.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    for (final l in [_prefs, _providers, _budget, _imported]) {
      l.removeListener(_rebuild);
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          children: [
            Row(
              children: [
                InkWell(
                  key: const Key('settings-back'),
                  onTap: () => context.go('/engine'),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: SofeyLook.border),
                    ),
                    child: Icon(Icons.chevron_left, color: SofeyLook.text),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Settings', style: SofeyLook.display),
                      const SizedBox(height: 2),
                      Text('Everything Sofey keeps, and where',
                          style: SofeyLook.caption),
                    ],
                  ),
                ),
              ],
            ),
            if (_notice != null) ...[
              const SizedBox(height: 12),
              SofeyCard(
                color: SofeyLook.cardDeep,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_notice!, style: SofeyLook.caption),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _notice = null),
                      icon: Icon(Icons.close, size: 18, color: SofeyLook.muted),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            const SofeySectionLabel('Appearance'),
            const SizedBox(height: 8),
            SofeyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  for (final option in SofeyThemes.all) ...[
                    _themeRow(state, option),
                    if (option != SofeyThemes.all.last)
                      Divider(height: 1, color: SofeyLook.border),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            SofeyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Day / night', style: SofeyLook.cardTitle),
                              const SizedBox(height: 2),
                              Text('Day is the light look, night is the theme above.',
                                  style: SofeyLook.caption),
                            ],
                          ),
                        ),
                        ValueListenableBuilder<ThemeMode>(
                          valueListenable: sofeyThemeMode,
                          builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                            style: ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              foregroundColor:
                                  WidgetStatePropertyAll(SofeyLook.text),
                            ),
                            segments: const [
                              ButtonSegment(
                                  value: ThemeMode.light, label: Text('Day')),
                              ButtonSegment(
                                  value: ThemeMode.dark, label: Text('Night')),
                            ],
                            selected: {mode},
                            onSelectionChanged: (s) =>
                                sofeyThemeMode.value = s.first,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: SofeyLook.border),
                  _linkRow(
                    key: const Key('settings-scenes-row'),
                    title: 'Scenes',
                    subtitle: state.background.label,
                    onTap: () => context.go('/together/scene'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SofeySectionLabel('Engine'),
            const SizedBox(height: 8),
            SofeyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Who answers chat', style: SofeyLook.cardTitle),
                  const SizedBox(height: 2),
                  Text(_prefs.routing.help, style: SofeyLook.caption),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final r in EngineRouting.values) ...[
                        Expanded(
                          child: InkWell(
                            key: Key('routing-${r.name}'),
                            onTap: () => _prefs.setRouting(r),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _prefs.routing == r
                                    ? SofeyLook.navPill
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _prefs.routing == r
                                      ? SofeyLook.borderGold
                                      : SofeyLook.border,
                                ),
                              ),
                              child: Text(
                                r.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _prefs.routing == r
                                      ? SofeyLook.gold
                                      : SofeyLook.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (r != EngineRouting.values.last)
                          const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SofeyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Online providers',
                              style: SofeyLook.cardTitle),
                        ),
                        SofeyOutlineButton(
                          key: const Key('settings-add-provider'),
                          label: '+ Add',
                          dense: true,
                          color: SofeyLook.text,
                          onTap: _addProvider,
                        ),
                      ],
                    ),
                  ),
                  if (_providers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'No provider yet. Sofey runs on this phone until you '
                        'add one of your own keys.',
                        style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
                      ),
                    )
                  else
                    for (final p in _providers.entries) ...[
                      _providerRow(p),
                      if (p != _providers.entries.last)
                        Divider(height: 1, color: SofeyLook.border),
                    ],
                ],
              ),
            ),
            if (_providers.hasConfiguredProvider) ...[
              const SizedBox(height: 12),
              SofeyCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Online guard',
                                    style: SofeyLook.cardTitle),
                                const SizedBox(height: 2),
                                Text(_budgetLine(), style: SofeyLook.caption),
                              ],
                            ),
                          ),
                          Switch(
                            key: const Key('settings-online-fallback'),
                            value: _prefs.onlineFallback,
                            activeThumbColor: SofeyLook.bgBottom,
                            activeTrackColor: SofeyLook.gold,
                            onChanged: _prefs.setOnlineFallback,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SofeyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CPU threads', style: SofeyLook.cardTitle),
                              const SizedBox(height: 2),
                              Text(
                                _prefs.cpuThreads == 0
                                    ? 'Auto · 4 to 6 by core count'
                                    : '${_prefs.cpuThreads} threads',
                                style: SofeyLook.caption,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const Key('settings-threads-down'),
                          onPressed: () => _stepThreads(-1),
                          icon: Icon(Icons.remove_circle_outline,
                              color: SofeyLook.muted),
                        ),
                        Text(
                          _prefs.cpuThreads == 0 ? 'Auto' : '${_prefs.cpuThreads}',
                          style: SofeyLook.body
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          key: const Key('settings-threads-up'),
                          onPressed: () => _stepThreads(1),
                          icon: Icon(Icons.add_circle_outline,
                              color: SofeyLook.muted),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: SofeyLook.border),
                  _linkRow(
                    key: const Key('settings-import-row'),
                    title: 'Import a model',
                    subtitle: _imported.isEmpty
                        ? 'Bring a .gguf from this phone'
                        : '${_imported.entries.length} imported',
                    onTap: _importModel,
                  ),
                  for (final m in _imported.entries) ...[
                    Divider(height: 1, color: SofeyLook.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SofeyLook.body),
                                Text(m.sizeLabel, style: SofeyLook.caption),
                              ],
                            ),
                          ),
                          IconButton(
                            key: Key('imported-delete-${m.id}'),
                            tooltip: 'Remove',
                            onPressed: () => _removeImported(m),
                            icon: Icon(Icons.delete_outline,
                                size: 20, color: SofeyLook.danger),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Sofey 0.1.0 · everything above is stored on this phone',
                style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeRow(SofeyLocalState state, SofeyThemeOption option) {
    final selected = state.themeId == option.id;
    return InkWell(
      key: Key('theme-${option.id.storageKey}'),
      onTap: () => state.setTheme(option.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _swatches(option),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.label, style: SofeyLook.body),
                  Text(option.description, style: SofeyLook.caption),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? SofeyLook.gold : SofeyLook.faint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _swatches(SofeyThemeOption option) {
    final palette = SofeyColors.forTheme(option.id);
    return SizedBox(
      width: 64,
      child: Row(
        children: [
          for (final c in [palette.bgTop, palette.card, palette.gold])
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c,
                border: Border.all(color: SofeyLook.border),
              ),
            ),
        ],
      ),
    );
  }

  Widget _providerRow(ProviderEntry p) {
    return InkWell(
      key: Key('provider-${p.id}'),
      onTap: () => _editProvider(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.label, style: SofeyLook.body),
                  const SizedBox(height: 2),
                  Text(
                    p.configured
                        ? '${maskProviderKey(p.key)} · ${p.model}'
                        : 'No key yet · ${p.model.isEmpty ? 'set a model' : p.model}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SofeyLook.caption.copyWith(
                      color: p.configured ? SofeyLook.muted : SofeyLook.faint,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: SofeyLook.muted),
          ],
        ),
      ),
    );
  }

  Widget _linkRow({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Key? key,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
            Icon(Icons.chevron_right, color: SofeyLook.muted),
          ],
        ),
      ),
    );
  }

  String _budgetLine() {
    final first = _providers.firstConfigured;
    if (first == null) return 'No provider with a key yet';
    final used = _budget.usedToday(first.id);
    final cooldown = _budget.cooldownRemaining(first.id);
    if (cooldown != null) {
      return '${first.label} is cooling down for '
          '${cooldown.inMinutes + 1} more minutes';
    }
    return '${first.label} · $used of ${OnlineBudget.defaultDailyLimit} today';
  }

  void _stepThreads(int delta) {
    final current = _prefs.cpuThreads == 0 ? 0 : _prefs.cpuThreads;
    var next = current + delta;
    if (current == 0 && delta < 0) next = 8;
    if (next < 0) next = 0;
    if (next == 1) next = delta > 0 ? 2 : 0;
    if (next > 8) next = 8;
    _prefs.setCpuThreads(next);
  }

  Future<void> _addProvider() async {
    final kind = await showModalBottomSheet<ProviderKind>(
      context: context,
      backgroundColor: SofeyLook.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Text('Add a provider', style: SofeyLook.h2),
            const SizedBox(height: 4),
            Text('Each row carries its own key. Sofey tries them in order.',
                style: SofeyLook.caption),
            const SizedBox(height: 12),
            for (final preset in providerPresets)
              ListTile(
                key: Key('preset-${preset.kind.name}'),
                contentPadding: EdgeInsets.zero,
                title: Text(preset.label, style: SofeyLook.body),
                subtitle: preset.keysUrl.isEmpty
                    ? null
                    : Text('key from ${preset.keysUrl}',
                        style: SofeyLook.caption),
                trailing: Icon(Icons.add, color: SofeyLook.gold),
                onTap: () => Navigator.pop(ctx, preset.kind),
              ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    final entry = _providers.add(kind);
    await _editProvider(entry);
  }

  Future<void> _editProvider(ProviderEntry p) async {
    final keyController = TextEditingController(text: p.key);
    final baseController = TextEditingController(text: p.baseUrl);
    final modelController = TextEditingController(text: p.model);
    var obscure = true;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: StatefulBuilder(
            builder: (context, setSheet) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(p.label, style: SofeyLook.h2),
                  const SizedBox(height: 4),
                  Text(
                    presetFor(p.kind).keysUrl.isEmpty
                        ? 'Paste the key this provider gave you.'
                        : 'Get a key at ${presetFor(p.kind).keysUrl}',
                    style: SofeyLook.caption,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('provider-key-field'),
                    controller: keyController,
                    obscureText: obscure,
                    style: SofeyLook.body,
                    decoration: InputDecoration(
                      labelText: 'API key',
                      suffixIcon: IconButton(
                        onPressed: () => setSheet(() => obscure = !obscure),
                        icon: Icon(
                          obscure ? Icons.visibility_off : Icons.visibility,
                          size: 18,
                          color: SofeyLook.muted,
                        ),
                      ),
                    ),
                  ),
                  if (!p.isGoogle) ...[
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('provider-base-field'),
                      controller: baseController,
                      style: SofeyLook.body,
                      decoration:
                          const InputDecoration(labelText: 'Base URL'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('provider-model-field'),
                    controller: modelController,
                    style: SofeyLook.body,
                    decoration: const InputDecoration(labelText: 'Model'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TextButton(
                        key: const Key('provider-delete'),
                        onPressed: () async {
                          await _providers.remove(p.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Text('Remove',
                            style: TextStyle(color: SofeyLook.danger)),
                      ),
                      const Spacer(),
                      SofeyPill(
                        key: const Key('provider-save'),
                        label: 'Save',
                        dense: true,
                        onTap: () async {
                          await _providers.update(
                            p.id,
                            key: keyController.text,
                            baseUrl: p.isGoogle ? p.baseUrl : baseController.text,
                            model: modelController.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _importModel() async {
    try {
      final model = await SofeyModelImporter().pickAndImport();
      if (!mounted) return;
      setState(() {
        _notice = model == null
            ? null
            : '${model.name} is on this phone now. Pick it in the Engine tab to '
                'load it.';
      });
    } on ImportFailure catch (e) {
      if (mounted) setState(() => _notice = e.message);
    } catch (e) {
      if (mounted) setState(() => _notice = 'Import failed: $e');
    }
  }

  Future<void> _removeImported(ImportedModel m) async {
    await _imported.remove(m.id);
    if (mounted) {
      setState(() => _notice = '${m.name} removed from this phone.');
    }
  }
}
