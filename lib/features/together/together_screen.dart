import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/portrait.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/talk/talk_controller.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Together: home. Sofey's portrait, where you are (scene), the conversation
/// itself, and the composer.
///
/// The chat here is the real on-device loop — the same [TalkController] the
/// app shipped with: download a GGUF, load it into llama.cpp, stream a reply,
/// stop it. Nothing on this screen is a mock-up.
class TogetherScreen extends StatefulWidget {
  const TogetherScreen({super.key});

  @override
  State<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends State<TogetherScreen> {
  late final TalkController _controller =
      TalkController(confirmMobileData: _confirmMobileData);
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.init();
    _input.addListener(_onInputChanged);
    sofeyActiveTabIndex.addListener(_onTabVisibility);
  }

  @override
  void dispose() {
    sofeyActiveTabIndex.removeListener(_onTabVisibility);
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onTabVisibility() {
    if (sofeyActiveTabIndex.value == 0) _controller.refreshPresence();
  }

  void _onInputChanged() => setState(() {});

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<bool> _confirmMobileData(int megabytes) async {
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SofeyLook.card,
        title: const Text('Use mobile data?'),
        content: Text(
            'The model is about $megabytes MB. Download it on mobile data?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Wait for Wi-Fi')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Download')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty || !_controller.canSend) return;
    _input.clear();
    await _controller.send(text);
  }

  void _useChip(String text) {
    _input.text = text;
    _input.selection =
        TextSelection.collapsed(offset: _input.text.length);
  }

  void _openScene() {
    context.go('/together/scene');
  }

  void _openCall() {
    context.go('/talk');
  }

  void _explainVoice() {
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
              Text('Voice notes', style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Recording a voice note is not wired in this build. Typing '
                'works right now, and the replies are generated on this phone.',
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

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: ListenableBuilder(
              listenable: state,
              builder: (context, _) => _Header(
                sceneLabel: state.background.label,
                onCall: _openCall,
                onScene: _openScene,
              ),
            ),
          ),
          Expanded(child: _conversation()),
          _engineStrip(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SofeyChip(
                  label: 'Reflect on today',
                  onTap: () => _useChip('Help me reflect on today'),
                ),
                SofeyChip(
                  label: 'Check in on me',
                  onTap: () => _useChip('Check in on me'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
            child: _composer(),
          ),
        ],
      ),
    );
  }

  Widget _conversation() {
    final turns = _controller.turns;
    final streaming = _controller.streaming;
    final showStreaming = streaming.isNotEmpty || _controller.isStreaming;
    if (turns.isEmpty && !showStreaming) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Nothing said yet today.\nReplies are generated on this phone.',
            textAlign: TextAlign.center,
            style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
          ),
        ),
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      itemCount: turns.length + (showStreaming ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= turns.length) {
          return _Bubble(
            text: streaming.isEmpty ? '…' : streaming,
            fromUser: false,
          );
        }
        final turn = turns[index];
        return _Bubble(text: turn.text, fromUser: turn.fromUser);
      },
    );
  }

  Widget _engineStrip() {
    final t = _controller;
    final tier = t.tier;
    final sizeMb = (tier.bytes / (1024 * 1024)).round();
    final Widget? child = switch (t.status) {
      TalkStatus.checking => Text('Checking this phone…',
          style: SofeyLook.caption.copyWith(color: SofeyLook.faint)),
      TalkStatus.noModel => Row(
          children: [
            Expanded(
              child: Text(
                'No model on this phone yet.',
                style: SofeyLook.caption,
              ),
            ),
            SofeyPill(
              label: 'Download $sizeMb MB',
              dense: true,
              onTap: t.downloadModel,
            ),
          ],
        ),
      TalkStatus.downloading => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: t.downloadProgress == 0 ? null : t.downloadProgress,
                minHeight: 4,
                backgroundColor: SofeyLook.cardAlt,
                color: SofeyLook.gold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Downloading the model · ${(t.downloadProgress * 100).toStringAsFixed(0)}%',
              style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
            ),
          ],
        ),
      TalkStatus.modelReady => Row(
          children: [
            Expanded(
              child: Text('Model on this phone.', style: SofeyLook.caption),
            ),
            SofeyPill(
              label: 'Load into memory',
              dense: true,
              onTap: t.loadModel,
            ),
          ],
        ),
      TalkStatus.loading => Row(
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text('Loading into memory…', style: SofeyLook.caption),
          ],
        ),
      TalkStatus.engineReady => null,
      TalkStatus.error => Row(
          children: [
            Expanded(
              child: Text(
                t.error ?? 'Something needs attention.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SofeyLook.caption.copyWith(color: SofeyLook.danger),
              ),
            ),
            SofeyOutlineButton(
              label: 'Try again',
              dense: true,
              onTap: t.loadModel,
            ),
          ],
        ),
    };
    if (child == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
      child: SofeyCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        color: SofeyLook.cardDeep,
        child: child,
      ),
    );
  }

  Widget _composer() {
    final canSend = _controller.canSend && _input.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      decoration: BoxDecoration(
        color: SofeyLook.cardDeep.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: SofeyLook.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('together-composer'),
              controller: _input,
              enabled: _controller.canSend,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: SofeyLook.body,
              cursorColor: SofeyLook.gold,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: _controller.canSend
                    ? 'Message Sofey'
                    : 'Load the model to start',
                hintStyle: SofeyLook.caption.copyWith(color: SofeyLook.faint),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Voice note',
            onPressed: _explainVoice,
            icon: const Icon(Icons.mic_none, color: SofeyLook.muted),
          ),
          if (_controller.isStreaming)
            InkWell(
              key: const Key('together-stop'),
              onTap: _controller.stop,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: SofeyLook.cardAlt,
                ),
                child: const Icon(Icons.stop, color: SofeyLook.text, size: 20),
              ),
            )
          else
            InkWell(
              key: const Key('together-send'),
              onTap: canSend ? _send : null,
              borderRadius: BorderRadius.circular(22),
              child: Opacity(
                opacity: canSend ? 1 : 0.4,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SofeyLook.pill,
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: SofeyLook.bgBottom, size: 19),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.sceneLabel,
    required this.onCall,
    required this.onScene,
  });

  final String sceneLabel;
  final VoidCallback onCall;
  final VoidCallback onScene;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 238,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: SofeyPortrait(width: 190, height: 226, radius: 26),
          ),
          Positioned(
            left: 0,
            top: 2,
            child: const SofeyStatusPill(label: 'On this phone'),
          ),
          Positioned(
            right: 6,
            top: 8,
            child: SofeyPill(label: 'Call', dense: true, onTap: onCall),
          ),
          Positioned(
            left: 0,
            bottom: 46,
            child: SizedBox(
              width: 170,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sofey', style: SofeyLook.display),
                  const SizedBox(height: 2),
                  Text('Warm, curious', style: SofeyLook.caption),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: InkWell(
              key: const Key('together-scene-pill'),
              onTap: onScene,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: SofeyLook.cardDeep.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: SofeyLook.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Scene · $sceneLabel',
                        style: const TextStyle(
                            fontSize: 13.5, color: SofeyLook.text)),
                    const Icon(Icons.chevron_right,
                        size: 18, color: SofeyLook.muted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.fromUser});

  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      decoration: BoxDecoration(
        color: fromUser ? SofeyLook.userBubble : SofeyLook.botBubble,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(fromUser ? 18 : 6),
          bottomRight: Radius.circular(fromUser ? 6 : 18),
        ),
        border: Border.all(color: SofeyLook.border),
      ),
      child: Text(text, style: SofeyLook.body),
    );
    if (fromUser) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: bubble);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipOval(
          child: SizedBox(
            width: 26,
            height: 26,
            child: Image.memory(
              sofeyPortraitBytes,
              fit: BoxFit.cover,
              cacheWidth: 120,
              gaplessPlayback: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(child: bubble),
      ],
    );
  }
}
