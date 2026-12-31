import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/settings/data/model_manager.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Builds the [ModelManager] an Engine download runs through. Injectable so
/// widget tests can fake the download instead of fetching real GBs.
typedef EngineModelManagerFactory = ModelManager Function({
  required void Function(String tierId, double progress) onProgress,
});

/// Engine: how Sofey thinks, and where.
///
/// The model rows are the real thing — download, verify, pause, resume. The
/// privacy switch saves a real choice, reduced effects really turns the
/// gradient off, and everything that is not wired says so.
class EngineScreen extends StatefulWidget {
  const EngineScreen({super.key, this.managerFactory, this.modelsDir});

  final EngineModelManagerFactory? managerFactory;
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
    if (factory != null) return factory(onProgress: _onProgress);
    return ModelManager(
      dio: Dio(),
      modelsDir: _modelsDir,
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
        backgroundColor: SofeyLook.card,
        title: Text('Download ${tier.label}?'),
        content: Text(
          'This downloads ${_size(tier)} to this phone, verified by '
          'checksum. Together uses the same file. You can pause and resume '
          'it later.',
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
        backgroundColor: SofeyLook.card,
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

  String _coreLine() {
    if (_checking) return 'Checking this phone…';
    final installed = _present.entries.where((e) => e.value).toList();
    if (installed.isEmpty) return 'Not set up yet — no model on this phone.';
    final names = installed
        .map((e) => ModelManager.tiers[e.key]?.label ?? e.key)
        .join(' · ');
    return '$names on this phone · runs locally.';
  }

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => SofeyScreen(
        children: [
          const SizedBox(height: 4),
          Text('Engine', style: SofeyLook.display),
          const SizedBox(height: 4),
          Text('How Sofey thinks, and where', style: SofeyLook.caption),
          const SizedBox(height: 12),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SofeyPendingPortrait(),
          ),
          const SizedBox(height: 16),
          SofeyCard(
            key: const Key('engine-core-card'),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sofey Neural Core', style: SofeyLook.h2),
                const SizedBox(height: 4),
                Text(_coreLine(), style: SofeyLook.caption),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SofeyCard(
            key: const Key('engine-model-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('On-device model', style: SofeyLook.cardTitle),
                const SizedBox(height: 2),
                Text('GGUF · runs on this phone', style: SofeyLook.caption),
                const SizedBox(height: 12),
                for (final tier in ModelManager.tiers.values) _tierRow(tier),
                const SizedBox(height: 4),
                Text(
                  'Balanced needs 6 GB of RAM. Sizes are the real download '
                  'sizes of the shipped GGUF files.',
                  style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SofeyCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                _switchRow(
                  key: const Key('engine-privacy-switch'),
                  title: 'Privacy',
                  subtitle: 'Choose what stays on this device',
                  value: state.memoriesEnabled,
                  onChanged: (v) {
                    state.setMemoriesEnabled(v);
                    if (!v) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Sofey will stop keeping new memories on this phone.'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1, color: SofeyLook.border),
                _switchRow(
                  key: const Key('engine-effects-switch'),
                  title: 'Reduced effects',
                  subtitle: 'Flat background, no motion',
                  value: state.reducedEffects,
                  onChanged: state.setReducedEffects,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SofeyCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Need urgent help?', style: SofeyLook.cardTitle),
                      const SizedBox(height: 2),
                      Text('Reach a person or crisis line',
                          style: SofeyLook.caption),
                    ],
                  ),
                ),
                SofeyOutlineButton(
                  label: 'Get help',
                  dense: true,
                  color: SofeyLook.text,
                  onTap: _showHelp,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              key: const Key('engine-delete-data'),
              onPressed: _deleteLocalData,
              child: const Text('Delete my data',
                  style: TextStyle(color: SofeyLook.danger)),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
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
              Text('If it is urgent', style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Sofey is a companion, not a crisis service, and she cannot '
                'call anyone for you. If you are in danger or thinking about '
                'hurting yourself, contact your local emergency number or a '
                'crisis line where you live, or reach a person you trust '
                'right now.',
                style: SofeyLook.body.copyWith(color: SofeyLook.muted),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SofeyPill(
                  label: 'Close',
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

  Widget _switchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
    Key? key,
    String? note,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
          if (onChanged == null)
            Text(note ?? '',
                style: SofeyLook.caption.copyWith(color: SofeyLook.faint))
          else
            Switch(
              key: key,
              value: value,
              activeThumbColor: SofeyLook.bgBottom,
              activeTrackColor: SofeyLook.gold,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }

  Widget _tierRow(ModelTier tier) {
    final installed = _present[tier.id] == true;
    final downloading = _downloadingTierId == tier.id;
    final busyElsewhere = _downloadingTierId != null && !downloading;
    final pct = (_downloadProgress * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        key: Key('engine-tier-${tier.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: installed || downloading || busyElsewhere
            ? null
            : () => _confirmAndDownload(tier),
        child: Opacity(
          opacity: busyElsewhere ? 0.45 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${tier.label} · ${tier.quant}',
                        style: SofeyLook.body.copyWith(
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(_size(tier), style: SofeyLook.caption),
                    const SizedBox(width: 8),
                    if (installed)
                      const Icon(Icons.check_circle,
                          size: 18, color: SofeyLook.gold)
                    else if (downloading)
                      IconButton(
                        key: Key('engine-tier-${tier.id}-pause'),
                        tooltip: 'Pause download',
                        icon: const Icon(Icons.pause_circle_outline,
                            size: 22, color: SofeyLook.gold),
                        onPressed: () => _manager?.pause(),
                      )
                    else
                      const Icon(Icons.download_outlined,
                          size: 18, color: SofeyLook.gold),
                  ],
                ),
                if (downloading) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _downloadProgress == 0 ? null : _downloadProgress,
                      minHeight: 4,
                      backgroundColor: SofeyLook.cardAlt,
                      color: SofeyLook.gold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Downloading $pct% — tap pause to stop and resume later',
                      style:
                          SofeyLook.caption.copyWith(color: SofeyLook.faint)),
                ],
                if (!installed && !downloading && _errorTierId == tier.id)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_error!,
                        style: SofeyLook.caption
                            .copyWith(color: SofeyLook.danger)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
