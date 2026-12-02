import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../tv/tv_widgets.dart';
import 'voice_api.dart';
import 'voice_controller.dart';

enum _Pairing { loading, waiting, claimed, expired, failed }

/// Shows a code and waits until a phone with a voice claims it; this device
/// then joins that phone's household (CONTRACTS §6). On a TV ([phone] false)
/// and on a phone that wants the voice recorded on another one.
class PairingDialog extends ConsumerStatefulWidget {
  const PairingDialog({super.key, this.phone = false, this.pollEvery = const Duration(seconds: 3)});
  final bool phone;
  final Duration pollEvery;

  @override
  ConsumerState<PairingDialog> createState() => _PairingDialogState();
}

class _PairingDialogState extends ConsumerState<PairingDialog> {
  var _state = _Pairing.loading;
  PairingCode? _code;
  String? _message;
  Timer? _poll;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    _poll?.cancel();
    final api = ref.read(voiceApiProvider);
    setState(() {
      _state = _Pairing.loading;
      _message = null;
    });
    if (api == null) return _fail(msgOffline);
    try {
      final code = await api.createPairing();
      if (!mounted) return;
      setState(() {
        _code = code;
        _state = _Pairing.waiting;
      });
      _poll = Timer.periodic(widget.pollEvery, (_) => _check(api));
    } on VoiceApiException catch (e) {
      _fail(e.message);
    }
  }

  Future<void> _check(VoiceApi api) async {
    final code = _code;
    if (_checking || code == null) return;
    if (DateTime.now().isAfter(code.expiresAt)) return _expire();
    _checking = true;
    try {
      if (!await api.pairingClaimed(code.code) || !mounted) return;
      _poll?.cancel();
      if (!widget.phone) Telemetry.feature('tv_pair');
      setState(() => _state = _Pairing.claimed);
      unawaited(ref.read(voiceProvider.notifier).paired());
    } on VoiceApiException catch (e) {
      // 404 = the code expired or was replaced; a network blip just waits.
      if (e.status == 404) _expire();
    } finally {
      _checking = false;
    }
  }

  void _expire() {
    _poll?.cancel();
    if (mounted) setState(() => _state = _Pairing.expired);
  }

  void _fail(String message) {
    if (!mounted) return;
    Telemetry.errorShown('voice_api');
    setState(() {
      _state = _Pairing.failed;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final phone = widget.phone;
    final text = TextStyle(fontSize: phone ? 16 : Tv.text);
    final code = _code;
    final body = switch (_state) {
      _Pairing.loading => const Center(child: CircularProgressIndicator()),
      _Pairing.waiting => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(phone ? S.receiveInstructions : S.pairInstructions, textAlign: TextAlign.center, style: text),
            SizedBox(height: phone ? 16 : 24),
            Text(
              S.pairCodeSpaced(code!.code),
              key: const ValueKey('pair-code'),
              style: TextStyle(fontSize: phone ? 40 : 64, letterSpacing: phone ? 6 : 8, color: Night.accent),
            ),
            const SizedBox(height: 16),
            Text(S.pairWaiting, style: TextStyle(color: Night.textDim, fontSize: phone ? 14 : Tv.textSmall)),
          ],
        ),
      _Pairing.claimed => Text(phone ? S.pairPhoneDone : S.pairDone, textAlign: TextAlign.center, style: text),
      _Pairing.expired => Text(S.pairExpired, textAlign: TextAlign.center, style: text),
      _Pairing.failed => Text(_message ?? msgServer, textAlign: TextAlign.center, style: text),
    };
    final retry = _state == _Pairing.expired || _state == _Pairing.failed;
    void close() => Navigator.of(context).pop();
    if (phone) {
      return AlertDialog(
        title: Text(S.receiveVoice),
        content: body,
        actions: [
          if (retry) TextButton(onPressed: _start, child: Text(S.pairNewCode)),
          TextButton(onPressed: close, child: Text(S.pairClose)),
        ],
      );
    }
    return AlertDialog(
      title: Text(S.pairTitle, style: TextStyle(fontSize: Tv.title)),
      content: SizedBox(width: 560, child: body),
      actions: [
        if (retry) TvButton(autofocus: true, onPressed: _start, child: Text(S.pairNewCode)),
        TvButton(autofocus: !retry, onPressed: close, child: Text(S.pairClose)),
      ],
    );
  }
}
