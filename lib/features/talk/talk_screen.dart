import 'package:flutter/material.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/talk/talk_controller.dart';

/// Talk tab: one vertical slice of on-device inference.
///
/// Download a GGUF, load it into llama.cpp, type a message, watch the reply
/// stream token by token, cancel it. Nothing here talks to the network except
/// the model download itself.
class TalkScreen extends StatefulWidget {
  const TalkScreen({super.key});

  @override
  State<TalkScreen> createState() => _TalkScreenState();
}

class _TalkScreenState extends State<TalkScreen> {
  late final TalkController _controller =
      TalkController(confirmMobileData: _confirmMobileData);
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.init();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<bool> _confirmMobileData(int megabytes) async {
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Use mobile data?'),
        content: Text(
          'The model is about $megabytes MB. Download it on mobile data?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Wait for Wi-Fi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Download'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    await _controller.send(text);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SofeyTokens>()!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(t.screenPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sofey',
                          style: t.title.copyWith(color: t.text, fontSize: 26)),
                      Text(_stateLine(),
                          key: const Key('talk-state-line'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.caption
                              .copyWith(color: t.textMuted, fontSize: 13.5)),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Voice call joins next — type for now',
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.surface,
                      border: Border.all(color: SofeyPalette.gold),
                    ),
                    child: Icon(Icons.mic_none,
                        color: t.textMuted, size: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _engineCard(t),
            if (_controller.error != null) ...[
              const SizedBox(height: 8),
              Text(
                _controller.error!,
                style: t.caption.copyWith(color: t.danger),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(child: _conversation(t)),
            const SizedBox(height: 12),
            _composer(t),
          ],
        ),
      ),
    );
  }

  String _stateLine() {
    if (_controller.isStreaming) return 'Sofey is replying…';
    switch (_controller.status) {
      case TalkStatus.checking:
        return 'Checking this phone…';
      case TalkStatus.noModel:
        return 'Download the model to start';
      case TalkStatus.downloading:
        return 'Downloading the model…';
      case TalkStatus.modelReady:
        return 'Model on this phone — tap Load';
      case TalkStatus.loading:
        return 'Loading into memory…';
      case TalkStatus.engineReady:
        return 'Ready when you are';
      case TalkStatus.error:
        return 'Something needs attention';
    }
  }

  Widget _engineCard(SofeyTokens t) {
    final tier = _controller.tier;
    final sizeMb = (tier.bytes / (1024 * 1024)).round();
    final Widget action;
    switch (_controller.status) {
      case TalkStatus.checking:
        action = Text('Checking model…', style: t.caption.copyWith(color: t.textMuted));
        break;
      case TalkStatus.noModel:
        action = FilledButton(
          onPressed: _controller.downloadModel,
          child: Text('Download model ($sizeMb MB)'),
        );
        break;
      case TalkStatus.downloading:
        action = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _controller.downloadProgress,
              backgroundColor: t.surfaceAlt,
              color: t.accent,
            ),
            const SizedBox(height: 6),
            Text(
              'Downloading ${(_controller.downloadProgress * 100).toStringAsFixed(0)}%',
              style: t.caption.copyWith(color: t.textMuted),
            ),
          ],
        );
        break;
      case TalkStatus.modelReady:
        action = FilledButton(
          onPressed: _controller.loadModel,
          child: const Text('Load model'),
        );
        break;
      case TalkStatus.loading:
        action = Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text('Loading into memory…', style: t.caption.copyWith(color: t.textMuted)),
          ],
        );
        break;
      case TalkStatus.engineReady:
        action = Row(
          children: [
            Icon(Icons.check_circle, size: 16, color: t.success),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Engine ready · ctx ${_controller.tier.ctx}',
                style: t.caption.copyWith(color: t.textMuted),
              ),
            ),
            TextButton(
              onPressed: _controller.loadModel,
              child: const Text('Reload'),
            ),
          ],
        );
        break;
      case TalkStatus.error:
        action = FilledButton(
          onPressed: _controller.loadModel,
          child: const Text('Try again'),
        );
        break;
    }

    return Container(
      padding: EdgeInsets.all(t.cardPad),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radiusCard),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tier.label.isEmpty ? 'Model: ${tier.id}' : tier.label, style: t.body.copyWith(color: t.text)),
          const SizedBox(height: 2),
          Text(
            '${tier.quant} · $sizeMb MB · llama.cpp arm64',
            style: t.caption.copyWith(color: t.textMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final offered in _controller.offeredTiers)
                ChoiceChip(
                  label: Text(offered.label),
                  selected: offered.id == _controller.tierId,
                  onSelected: (_) => _controller.selectTier(offered.id),
                ),
            ],
          ),
          const SizedBox(height: 10),
          action,
        ],
      ),
    );
  }

  Widget _conversation(SofeyTokens t) {
    final turns = _controller.turns;
    final streaming = _controller.streaming;
    if (turns.isEmpty && streaming.isEmpty) {
      return Center(
        child: Text(
          'Say something to Sofey. Replies are generated on this phone once the model is loaded.',
          textAlign: TextAlign.center,
          style: t.caption.copyWith(color: t.textMuted),
        ),
      );
    }
    return ListView.separated(
      controller: _scroll,
      itemCount: turns.length + (streaming.isEmpty ? 0 : 1),
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index >= turns.length) {
          return _bubble(t, streaming.isEmpty ? '…' : streaming, fromUser: false);
        }
        final turn = turns[index];
        return _bubble(t, turn.text, fromUser: turn.fromUser);
      },
    );
  }

  Widget _bubble(SofeyTokens t, String text, {required bool fromUser}) {
    return Align(
      alignment: fromUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: EdgeInsets.symmetric(horizontal: t.cardPad, vertical: 10),
        decoration: BoxDecoration(
          color: fromUser ? SofeyPalette.indigo : t.surface,
          borderRadius: BorderRadius.circular(t.radiusInput),
          border: Border.all(color: t.border),
        ),
        child: Text(text,
            style: t.arabicBody.copyWith(
                color: fromUser ? Colors.white : t.text)),
      ),
    );
  }

  Widget _composer(SofeyTokens t) {
    final canSend = _controller.canSend;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _input,
            enabled: canSend,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            style: t.arabicBody.copyWith(color: t.text),
            decoration: InputDecoration(
              hintText: canSend ? 'اكتب لصوفي…' : 'Load the model first',
              hintStyle: t.caption.copyWith(color: t.textMuted),
              filled: true,
              fillColor: t.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radiusInput),
                borderSide: BorderSide(color: t.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radiusInput),
                borderSide: BorderSide(color: t.border),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (_controller.isStreaming)
          IconButton.filled(
            onPressed: _controller.stop,
            icon: const Icon(Icons.stop),
            tooltip: 'Stop',
          )
        else
          IconButton.filled(
            onPressed: canSend ? _send : null,
            icon: const Icon(Icons.send),
            tooltip: 'Send',
          ),
      ],
    );
  }
}
