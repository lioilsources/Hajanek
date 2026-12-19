import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

import '../../core/providers.dart';
import '../../core/review.dart';
import '../../core/script/script.dart';
import '../../core/strings.dart';
import '../../core/telemetry.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/catalog_models.dart';
import '../settings/settings_controller.dart';
import '../timer/sleep_timer.dart';
import '../voice/bundled_voice.dart';
import 'audio_engine.dart';
import 'audio_handler.dart';
import 'ritual.dart';
import 'script_sequencer.dart';
import 'system_tts.dart';
import 'voice_source.dart';

enum SessionKind { tale, mixer }

class PlayerState {
  const PlayerState({
    this.kind,
    this.tale,
    this.voiceId,
    this.layers = const [],
    this.balance = 0.5,
    this.playing = false,
    this.phase = RitualPhase.idle,
    this.timer = const SleepTimerOption.off(),
    this.timerRemaining,
    this.progress = 0,
    this.section,
    this.introRemaining,
  });

  final SessionKind? kind;
  final Tale? tale;
  final String? voiceId;
  final List<MixLayer> layers;
  final double balance;
  final bool playing;
  final RitualPhase phase;
  final SleepTimerOption timer;
  final Duration? timerRemaining;

  /// Share of the script already spoken, 0..1.
  final double progress;

  /// Script section being read (`uvod` … `dojezd`).
  final String? section;

  /// Countdown to the voice during the ambient-only intro.
  final Duration? introRemaining;

  bool get active => kind != null;
  String get title => tale?.title ?? S.mixerTitle;

  PlayerState copyWith({
    List<MixLayer>? layers,
    double? balance,
    bool? playing,
    RitualPhase? phase,
    SleepTimerOption? timer,
    Duration? Function()? timerRemaining,
    double? progress,
    String? section,
    Duration? Function()? introRemaining,
  }) =>
      PlayerState(
        kind: kind,
        tale: tale,
        voiceId: voiceId,
        layers: layers ?? this.layers,
        balance: balance ?? this.balance,
        playing: playing ?? this.playing,
        phase: phase ?? this.phase,
        timer: timer ?? this.timer,
        timerRemaining: timerRemaining == null ? this.timerRemaining : timerRemaining(),
        progress: progress ?? this.progress,
        section: section ?? this.section,
        introRemaining: introRemaining == null ? this.introRemaining : introRemaining(),
      );
}

/// Overridden in main(); null in widget tests (no platform audio).
final audioEngineProvider = Provider<AudioEngine?>((ref) => null);
final audioHandlerProvider = Provider<HajanekAudioHandler?>((ref) => null);
final systemTtsProvider = Provider<SystemTtsSource?>((ref) => null);
final clipOutputProvider = Provider<ClipOutput?>((ref) => null);

/// `applicationSupport/voices`; clips of voice X live in `{dir}/X/`.
final voicesDirProvider = Provider<String?>((ref) => null);

/// Asset paths of the built-in voice's clips (from the asset manifest in main()).
final bundledClipsProvider = Provider<Set<String>>((ref) => const {});

final playerProvider = NotifierProvider<PlayerController, PlayerState>(PlayerController.new);

/// Volume multipliers for a balance slider value b in 0..1.
({double voice, double background}) balanceGains(double b) => (
      voice: math.min(1.0, 2 * (1 - b)),
      background: math.min(1.0, 2 * b),
    );

class PlayerController extends Notifier<PlayerState> {
  static const tickEvery = Duration(milliseconds: 250);

  AudioEngine? get _engine => ref.read(audioEngineProvider);
  DateTime _now() => ref.read(clockProvider)();

  RitualMachine? _ritual;
  ScriptSequencer? _script;
  VoiceSource? _voice;
  SleepTimer _timer = SleepTimer(const SleepTimerOption.off());
  Timer? _ticker;
  bool _voiceStarted = false;
  int? _historyId;

  // Measuring only (docs/telemetry.md); nothing in playback reads these.
  TelemetryFlow? _flow;
  DateTime? _flowStartedAt;
  bool _voiceDone = false;

  @override
  PlayerState build() {
    final s = ref.read(settingsProvider);
    final handler = ref.read(audioHandlerProvider);
    if (handler != null) {
      handler
        ..onPlay = resume
        ..onPause = pause
        ..onStop = stop;
    }
    ref.onDispose(() {
      _ticker?.cancel();
      _script?.stop();
    });
    listenSelf((_, p) => telemetryAudio = !p.active
        ? 'none'
        : !p.playing
            ? 'paused'
            : p.kind == SessionKind.tale
                ? 'tale'
                : 'jukebox');
    return PlayerState(layers: s.lastMix, balance: s.balance, timer: s.timer);
  }

  VoiceSource _voiceFor(String voiceId, Script script) {
    final system = ref.read(systemTtsProvider) ?? SilentVoiceSource();
    final out = ref.read(clipOutputProvider);
    final dir = ref.read(voicesDirProvider);
    final builtIn = voiceId == bundledVoice.id;
    final bundled = builtIn ? ref.read(bundledClipsProvider) : const <String>{};
    if (voiceId == systemVoiceId || out == null || (dir == null && bundled.isEmpty)) return system;
    final cloned = ClonedVoiceSource(
      voiceId: voiceId,
      clipDir: dir == null ? null : '$dir/$voiceId',
      output: out,
      fallback: system,
      bundled: bundled,
      assetFor: bundledVoice.assetPath,
    );
    // The built-in voice reads a tale only whole: a paid tale (or one changed
    // since the build) would otherwise switch voices on its shared sentences.
    if (builtIn && !script.items.whereType<Utterance>().every(cloned.hasClip)) return system;
    return cloned;
  }

  /// Returns false when the tale's script can't be loaded.
  Future<bool> startTale({
    required Tale tale,
    required List<MixLayer> layers,
    required bool ritual,
  }) async {
    final settings = ref.read(settingsProvider);
    final Script script;
    try {
      final text = await ref.read(catalogProvider.notifier).loadScript(tale.script());
      if (text == null) return false;
      script = parseScript(text, vocative: settings.vocative);
    } on Object {
      return false;
    }
    await stop(reason: 'replaced');
    final now = _now();
    final voice = _voice = _voiceFor(settings.voiceId, script);
    final items = script.items;
    _script = ScriptSequencer(
      items: items,
      voice: voice,
      onProgress: (next) => _onScriptProgress(next, items.length),
      onCompleted: _onVoiceCompleted,
    );
    _ritual = RitualMachine(settings.ritualConfig(enabled: ritual))..start(now);
    _timer = SleepTimer(state.timer)..start(now);
    _voiceStarted = false;
    state = PlayerState(
      kind: SessionKind.tale,
      tale: tale,
      voiceId: settings.voiceId,
      layers: layers,
      balance: state.balance,
      playing: true,
      phase: _ritual!.phase,
      timer: state.timer,
      section: _script!.section,
    );
    _startFlow(Telemetry.flow('tale_play', {
      'tale': telemetryTale(tale.id),
      'voice': voice is! ClonedVoiceSource
          ? 'system'
          : voice.voiceId == bundledVoice.id
              ? 'builtin'
              : 'parent',
      'ritual': ritual,
      'timer': telemetryTimer(state.timer),
      'layers': layers.length,
    }, _flowEndProps));
    await _applyLayers();
    _engine?.playAmbient();
    _startTicker();
    return true;
  }

  /// Standalone jukebox: just the ambient layers.
  Future<void> startMixer() async {
    if (state.active) return resume();
    final now = _now();
    _ritual = null;
    _script = null;
    _timer = SleepTimer(
      state.timer.kind == SleepTimerKind.endOfTale ? const SleepTimerOption.off() : state.timer,
    )..start(now);
    state = PlayerState(
      kind: SessionKind.mixer,
      layers: state.layers,
      balance: state.balance,
      playing: true,
      timer: _timer.option,
    );
    Telemetry.feature('jukebox');
    _startFlow(Telemetry.flow('jukebox', {'layers': state.layers.length}, _flowEndProps));
    await _applyLayers();
    _engine?.playAmbient();
    _startTicker();
  }

  void _startFlow(TelemetryFlow f) {
    ref.read(reviewMomentProvider).busy = true;
    _flow = f;
    _flowStartedAt = _now();
    _voiceDone = false;
  }

  /// End properties of the open flow: wall-clock minutes (the screen is
  /// usually locked) and, for a tale, how much of it was read.
  Map<String, Object> _flowEndProps() {
    final started = _flowStartedAt;
    final mins = started == null ? 0 : _now().difference(started).inMinutes.clamp(0, 1440);
    if (_flow?.name != 'tale_play') return {'mins': mins};
    return {
      'mins': mins,
      'voice_done': _voiceDone,
      'pct': (state.progress * 100).round().clamp(0, 100),
    };
  }

  void _endFlow(String result) {
    final f = _flow;
    if (f == null) return;
    f.end(result, _flowEndProps());
    _flow = null;
    _flowStartedAt = null;
  }

  Future<void> pause() async {
    if (!state.active || !state.playing) return;
    _ritual?.pause(_now());
    state = state.copyWith(playing: false);
    await _script?.pause();
    await _engine?.pauseAmbient();
    _publish();
  }

  Future<void> resume() async {
    if (!state.active || state.playing) return;
    _ritual?.resume(_now());
    state = state.copyWith(playing: true);
    _engine?.playAmbient();
    if (_voiceStarted && _ritual?.phase == RitualPhase.voice) _script?.play();
    _tick();
  }

  Future<void> togglePlay() => state.playing ? pause() : resume();

  /// Skip the rest of the ambient-only intro.
  void startVoiceNow() {
    Telemetry.feature('ritual_skip');
    _ritual?.skipIntro(_now());
    _tick();
  }

  /// [reason] is for measuring only: `stop` (the parent), `timer`, `ok`
  /// (the ritual played out) or `replaced` (another session starts).
  Future<void> stop({String reason = 'stop'}) async {
    _endFlow(reason);
    _ticker?.cancel();
    _ticker = null;
    _ritual = null;
    _voiceStarted = false;
    final script = _script;
    _script = null;
    _voice = null;
    final wasActive = state.active;
    state = PlayerState(layers: state.layers, balance: state.balance, timer: state.timer);
    ref.read(reviewMomentProvider).busy = false;
    await script?.stop();
    if (wasActive) await _engine?.stopAll();
    _publish();
  }

  void setLayers(List<MixLayer> layers) {
    final l = layers.take(maxMixLayers).toList();
    state = state.copyWith(layers: l);
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(lastMix: l));
    if (state.active) {
      _applyLayers();
    }
  }

  /// The parent finished moving the voice ↔ background balance.
  void balanceChosen() => Telemetry.feature('balance');

  void setBalance(double b) {
    state = state.copyWith(balance: b.clamp(0.0, 1.0));
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(balance: state.balance));
    _tick();
  }

  void setTimer(SleepTimerOption option) {
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(timer: option));
    if (option.kind != SleepTimerKind.off) Telemetry.feature('timer');
    Telemetry.track('timer_set', {
      'timer': telemetryTimer(option),
      'during': state.kind == SessionKind.tale ? 'tale' : state.kind == SessionKind.mixer ? 'jukebox' : 'none',
    });
    final now = _now();
    _timer = SleepTimer(option)..start(now);
    final phase = _ritual?.phase;
    if (phase == RitualPhase.tail || phase == RitualPhase.fadeOut) _timer.taleFinished(now);
    state = state.copyWith(timer: option, timerRemaining: () => _timer.remaining(now));
    _tick();
  }

  Future<void> _applyLayers() async {
    final catalog = ref.read(catalogProvider);
    for (var i = 0; i < AudioEngine.layerSlots; i++) {
      final ambient = i < state.layers.length ? catalog.ambientRef(state.layers[i].ambient) : null;
      await _engine?.setLayer(i, ambient);
    }
    _tick();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(tickEvery, (_) => _tick());
    _tick();
  }

  void _tick() {
    if (!state.active) return;
    final now = _now();
    if (_timer.isExpired(now)) {
      stop(reason: 'timer');
      return;
    }
    var ambientGain = 1.0;
    var phase = state.phase;
    Duration? intro;
    final ritual = _ritual;
    if (ritual != null) {
      final frame = ritual.tick(now);
      phase = frame.phase;
      if (frame.phase == RitualPhase.done) {
        stop(reason: 'ok');
        return;
      }
      if (frame.voiceActive && !_voiceStarted && state.playing) {
        _voiceStarted = true;
        _script?.play();
        _recordStart(now);
      }
      ambientGain = frame.ambientGain;
      intro = ritual.introRemaining;
    }

    final master = _timer.gain(now);
    final g = balanceGains(state.balance);
    _voice?.setGain(g.voice * master);
    final engine = _engine;
    if (engine != null) {
      for (var i = 0; i < AudioEngine.layerSlots; i++) {
        final v = i < state.layers.length ? state.layers[i].volume : 0.0;
        engine.setLayerVolume(i, v * g.background * ambientGain * master);
      }
    }

    final remaining = _timer.remaining(now);
    if (phase != state.phase ||
        remaining?.inSeconds != state.timerRemaining?.inSeconds ||
        intro?.inSeconds != state.introRemaining?.inSeconds) {
      state = state.copyWith(phase: phase, timerRemaining: () => remaining, introRemaining: () => intro);
    }
    _publish();
  }

  void _onVoiceCompleted() {
    if (state.kind != SessionKind.tale) return;
    final now = _now();
    _ritual?.voiceCompleted(now);
    _timer.taleFinished(now);
    // The first tale read to its end is the app's first real use.
    _voiceDone = true;
    Telemetry.activation();
    ref.read(reviewMomentProvider).sessionCompleted();
    final id = _historyId;
    if (id != null) {
      ref.read(databaseProvider).finishHistory(id, now);
      _historyId = null;
    }
    _tick();
  }

  void _onScriptProgress(int next, int total) {
    if (state.kind != SessionKind.tale) return;
    state = state.copyWith(
      progress: total == 0 ? 1 : next / total,
      section: _script?.section,
    );
    _publish();
  }

  Future<void> _recordStart(DateTime now) async {
    final tale = state.tale;
    final voice = state.voiceId;
    if (tale == null || voice == null) return;
    try {
      _historyId = await ref.read(databaseProvider).startHistory(tale.id, voice, now);
    } on Object {
      _historyId = null;
    }
  }

  String? _lastPublished;

  /// Lock screen: tale title, and the section while the voice reads.
  void _publish() {
    final handler = ref.read(audioHandlerProvider);
    if (handler == null) return;
    final subtitle = state.kind == SessionKind.tale && state.phase == RitualPhase.voice
        ? S.section(state.section)
        : null;
    final key = '${state.active}|${state.playing}|${state.title}|$subtitle';
    if (key == _lastPublished) return;
    _lastPublished = key;
    handler.show(
      title: state.title,
      subtitle: subtitle,
      playing: state.playing,
      active: state.active,
    );
  }
}
