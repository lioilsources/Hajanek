import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

/// Numeric App Store id of Hajánek (`apple_id` in StoreMetrics `apps.yaml`).
const kAppStoreId = '6825362297';

/// The app's success checkpoint (`core_action` in `apps.yaml`): a tale read
/// to its end.
const kCoreAction = 'session_completed';

/// [LiveOpsStore] over the telemetry file store, so both live in one place.
class TelemetryLiveOpsStore implements LiveOpsStore {
  TelemetryLiveOpsStore(this.store);
  final TelemetryStore store;
  @override
  Future<String?> read(String key) => store.read(key);
  @override
  Future<void> write(String key, String value) => store.write(key, value);
  @override
  Future<void> remove(String key) => store.remove(key);
}

/// When to offer the native review dialog (`ol1n_liveops`).
///
/// The success checkpoint is a tale read to its end, but by then the child
/// is falling asleep and the screen is usually locked. So the moment is only
/// remembered; the dialog is offered when the parent opens the app again
/// at least [minGap] later (the next morning, as a rule), after
/// [foregroundWait] in the foreground with nothing playing. Whether the
/// dialog then really shows is up to the package rules and the store.
class ReviewMoment with WidgetsBindingObserver {
  ReviewMoment({
    required this.store,
    DateTime Function()? clock,
    void Function(String action)? coreAction,
    ReviewVerdict Function(String moment)? happyMoment,
    this.minGap = const Duration(hours: 1),
    this.foregroundWait = const Duration(seconds: 75),
  }) : _now = clock ?? DateTime.now,
       _coreAction = coreAction ?? Ol1nLiveOps.coreAction,
       _happyMoment = happyMoment ?? ((m) => Ol1nLiveOps.review.happyMoment(m));

  static const kPendingKey = 'hajanek_review_pending';

  final LiveOpsStore store;
  final Duration minGap;

  /// Longer than the package's minimum session (60 s).
  final Duration foregroundWait;
  final DateTime Function() _now;
  final void Function(String) _coreAction;
  final ReviewVerdict Function(String) _happyMoment;

  DateTime? _pending;
  bool _busy = false;
  bool _started = false;
  bool _observing = false;
  Timer? _timer;

  /// Load the remembered moment, follow the app lifecycle and arm now
  /// (a cold start counts as the parent opening the app).
  Future<void> start({bool observeLifecycle = true}) async {
    if (_started) return;
    _started = true;
    try {
      final ms = int.tryParse(await store.read(kPendingKey) ?? '');
      if (ms != null) _pending ??= DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {}
    if (observeLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    appResumed();
  }

  void dispose() {
    _timer?.cancel();
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    _observing = false;
  }

  /// A tale was read to its end (called by the player).
  void sessionCompleted() {
    _coreAction(kCoreAction);
    final t = _now();
    _pending = t;
    _write('${t.millisecondsSinceEpoch}');
  }

  /// A tale or the jukebox is open (playing or paused): never ask then.
  bool get busy => _busy;
  set busy(bool value) {
    _busy = value;
    if (value) _cancel();
  }

  void appResumed() {
    final p = _pending;
    if (!_started || _busy || p == null || _timer != null) return;
    if (_now().difference(p) < minGap) return;
    _timer = Timer(foregroundWait, _fire);
  }

  void appPaused() => _cancel();

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _fire() {
    _timer = null;
    if (_busy || _pending == null) return;
    if (_happyMoment(kCoreAction) != ReviewVerdict.ok) return;
    _pending = null;
    _write(null);
  }

  void _write(String? value) {
    unawaited(
      Future.sync(
        () => value == null ? store.remove(kPendingKey) : store.write(kPendingKey, value),
      ).catchError((Object _) {}),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        appResumed();
      case AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached:
        appPaused();
      case AppLifecycleState.inactive:
        break;
    }
  }
}

/// Overridden in `main` with the started instance; the default only counts
/// (tests, TV).
final reviewMomentProvider = Provider<ReviewMoment>((ref) => ReviewMoment(store: MemoryLiveOpsStore()));
