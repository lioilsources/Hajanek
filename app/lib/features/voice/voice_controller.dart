import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/form_factor.dart';
import '../../core/providers.dart';
import '../catalog/catalog_controller.dart';
import '../player/player_controller.dart';
import '../player/system_tts.dart';
import '../settings/settings_controller.dart';
import 'bundled_voice.dart';
import 'voice_api.dart';

/// A parent's voice as this phone remembers it (works offline).
class LocalVoice {
  const LocalVoice({
    required this.id,
    required this.name,
    this.status = VoiceStatus.pending,
    this.error,
    this.requested = const {},
    this.done = 0,
    this.total = 0,
    this.owned = true,
  });

  final String id;
  final String name;
  final VoiceStatus status;
  final String? error;

  /// tale id → script sha256 a render was requested for.
  final Map<String, String> requested;

  /// Sentences downloaded / sentences the server plans for all tales.
  final int done;
  final int total;

  /// Recorded on this device; false = came with pairing (TV), can't delete.
  final bool owned;

  bool get complete => status == VoiceStatus.ready && total > 0 && done >= total;

  LocalVoice copyWith({
    VoiceStatus? status,
    String? Function()? error,
    Map<String, String>? requested,
    int? done,
    int? total,
  }) =>
      LocalVoice(
        id: id,
        name: name,
        status: status ?? this.status,
        error: error == null ? this.error : error(),
        requested: requested ?? this.requested,
        done: done ?? this.done,
        total: total ?? this.total,
        owned: owned,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'status': status.name,
        'error': ?error,
        'requested': requested,
        'done': done,
        'total': total,
        'owned': owned,
      };

  factory LocalVoice.fromJson(Map<String, dynamic> j) => LocalVoice(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        status: VoiceStatus.values.asNameMap()[j['status']] ?? VoiceStatus.pending,
        error: j['error'] as String?,
        requested: {
          for (final e in ((j['requested'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
        },
        done: (j['done'] as num?)?.toInt() ?? 0,
        total: (j['total'] as num?)?.toInt() ?? 0,
        owned: j['owned'] as bool? ?? true,
      );

  static List<LocalVoice> decodeList(String? s) {
    if (s == null || s.isEmpty) return const [];
    try {
      return [for (final v in jsonDecode(s) as List) LocalVoice.fromJson(v as Map<String, dynamic>)];
    } on Object {
      return const [];
    }
  }
}

const parentVoicesKey = 'parent_voices';

/// Clips listed in [manifests] that aren't on disk with the right size,
/// one per utterance key (the same sentence in two tales is one clip).
List<(String, ClipInfo)> planClipDownloads(
  Iterable<RenderManifest> manifests,
  Map<String, int> localSizes,
) {
  final out = <(String, ClipInfo)>[];
  final seen = <String>{};
  for (final m in manifests) {
    for (final e in m.clips.entries) {
      if (!seen.add(e.key)) continue;
      final have = localSizes[e.key];
      if (have != null && (e.value.bytes <= 0 || have == e.value.bytes)) continue;
      out.add((e.key, e.value));
    }
  }
  return out;
}

/// Local voice list after the server listed the household's voices: new
/// ones are added, ones that came with pairing and are gone are dropped
/// (the phone deleted them); own voices are kept (a 404 marks them failed).
List<LocalVoice> mergeHouseholdVoices(List<LocalVoice> local, List<RemoteVoice> remote) {
  final byId = {for (final r in remote) r.id: r};
  return [
    for (final v in local)
      if (v.owned || byId.containsKey(v.id)) v,
    for (final r in remote)
      if (!local.any((v) => v.id == r.id) && r.status != VoiceStatus.deleting)
        LocalVoice(id: r.id, name: r.name, status: r.status, error: r.error, owned: r.owned),
  ];
}

/// A render was asked for, or every sentence is already on the server. Only
/// sentences shared with other tales (intro, refrain) don't count, so a tale
/// nobody rendered doesn't keep the voice from being complete.
bool isRendered(RenderManifest m) => m.status != 'none' || (m.total > 0 && m.done >= m.total);

/// (downloaded, planned) sentences over all manifests.
(int, int) clipProgress(Iterable<RenderManifest> manifests, Set<String> localKeys) {
  var done = 0;
  var total = 0;
  for (final m in manifests) {
    total += m.total;
    done += m.clips.keys.where(localKeys.contains).length;
  }
  return (done, total);
}

class VoiceState {
  const VoiceState({this.voices = const [], this.busy = false, this.message});
  final List<LocalVoice> voices;
  final bool busy;

  /// Last calm problem report (network etc.).
  final String? message;

  VoiceState copyWith({List<LocalVoice>? voices, bool? busy, String? Function()? message}) =>
      VoiceState(
        voices: voices ?? this.voices,
        busy: busy ?? this.busy,
        message: message == null ? this.message : message(),
      );
}

/// The voices to choose from: the built-in one (when the tales are in its
/// language and the household didn't bring the same voice) and the parent
/// voices on this device.
List<LocalVoice> voiceChoices(List<LocalVoice> voices, String contentLang) => [
      if (contentLang == bundledVoice.lang && !voices.any((v) => v.id == bundledVoice.id))
        LocalVoice(
            id: bundledVoice.id, name: bundledVoice.name, status: VoiceStatus.ready, done: 1, total: 1, owned: false),
      ...voices,
    ];

/// Overridden in main() with what drift holds under [parentVoicesKey].
final initialVoicesProvider = Provider<List<LocalVoice>>((ref) => const []);

/// Parent voice recording (cloning). Off in store builds until cloning has a
/// commercial engine and its purchase (docs/IAP_PLAN.md);
/// `--dart-define=VOICE_CLONING=true` turns it on as a free beta. Off, the
/// app talks to hajanek-api only once the parent pairs it with a device that
/// has a voice, or for the voices it already holds.
const voiceCloningEnabled = bool.fromEnvironment('VOICE_CLONING');
final voiceCloningProvider = Provider<bool>((ref) => voiceCloningEnabled);

/// The only language parent voices are rendered in (docs/I18N_PLAN.md).
const parentVoiceLang = 'cs';

/// Whether this device has voices to share (pairing a TV or another phone)
/// and the privacy note mentions them: with cloning on, or when it already
/// holds a parent voice (recorded in the beta, or shared by pairing).
bool voiceSyncEnabled({required bool cloning, required List<LocalVoice> voices}) =>
    cloning || voices.isNotEmpty;

/// Null in tests unless a mock is injected. A device that never registered
/// (no recording, no pairing) sends nothing through it.
final voiceApiProvider = Provider<VoiceApi?>((ref) => null);

/// Whether the phone has a voice for the current language: true / false
/// once flutter_tts has listed voices; null = unknown.
final systemVoiceAvailableProvider = FutureProvider<bool?>((ref) async {
  final tts = ref.watch(systemTtsProvider);
  if (tts == null) return null;
  tts.setLang(ref.watch(contentLangProvider));
  return await tts.voice() != null;
});

final voiceProvider = NotifierProvider<VoiceController, VoiceState>(VoiceController.new);

class VoiceController extends Notifier<VoiceState> {
  static const pollEvery = Duration(minutes: 2);
  Timer? _poll;
  Future<void>? _inFlight;

  @override
  VoiceState build() {
    ref.onDispose(() => _poll?.cancel());
    return VoiceState(voices: ref.read(initialVoicesProvider));
  }

  VoiceApi? get _api => ref.read(voiceApiProvider);

  /// A TV keeps polling: voices recorded on the paired phone appear and
  /// disappear there.
  bool get _tv => ref.read(formFactorProvider) == FormFactor.tv;

  bool get _settled => !_tv && state.voices.every((v) => v.complete || v.status == VoiceStatus.failed);

  /// One refresh now (a settled voice may still lack clips of tales added to
  /// the catalog since), then polls while some voice is still being prepared
  /// or downloaded.
  void startPolling() {
    if (_poll != null || _api == null) return;
    unawaited(refresh());
    if (_settled) return;
    _poll = Timer.periodic(pollEvery, (_) {
      if (_settled) {
        _poll?.cancel();
        _poll = null;
        return;
      }
      unawaited(refresh());
    });
  }

  /// After this device joined another one's household: the first refresh
  /// brings its voices, then poll until their clips are in.
  Future<void> paired() async {
    await refresh();
    startPolling();
  }

  Future<void> upload({
    required String samplePath,
    required String name,
    required String consentText,
  }) async {
    final api = _api;
    if (api == null) throw VoiceApiException(msgOffline);
    state = state.copyWith(busy: true, message: () => null);
    try {
      final remote = await api.createVoice(samplePath: samplePath, name: name, consentText: consentText);
      final v = LocalVoice(id: remote.id, name: remote.name.isEmpty ? name : remote.name, status: remote.status);
      _save([...state.voices, v]);
      ref.read(settingsProvider.notifier).update((s) => s.copyWith(voiceId: v.id));
      startPolling();
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> delete(String id) async {
    final api = _api;
    if (api == null) throw VoiceApiException(msgOffline);
    state = state.copyWith(busy: true, message: () => null);
    try {
      await api.deleteVoice(id);
      await _deleteClips(id);
      _save([for (final v in state.voices) if (v.id != id) v]);
      if (ref.read(settingsProvider).voiceId == id) {
        ref.read(settingsProvider.notifier).update((s) => s.copyWith(voiceId: systemVoiceId));
      }
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// One pass: voice status → render requests → manifests → clip downloads.
  /// A call while a pass runs joins it.
  Future<void> refresh() => _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<void> _refresh() async {
    final api = _api;
    if (api == null) return;
    String? message;
    try {
      // Never registered (no recording, no pairing): nothing on the server.
      if (!await api.hasDevice()) {
        // Voices remembered without a device token (lost keychain item):
        // the server can't be asked, say so instead of looking done.
        if (state.voices.isNotEmpty && ref.mounted) state = state.copyWith(message: () => msgServer);
        return;
      }
      _mergeHousehold(await api.listVoices());
    } on VoiceApiException catch (e) {
      debugPrint('$e');
      if (ref.mounted) state = state.copyWith(message: () => e.message);
      return;
    } on Object catch (e, st) {
      debugPrint('voice refresh: $e\n$st');
      if (ref.mounted) state = state.copyWith(message: () => msgServer);
      return;
    }
    if (!ref.mounted) return;
    for (final v in [...state.voices]) {
      try {
        await _refreshOne(api, v);
      } on _VoiceGone {
        // Deleted while refreshing (or the app is shutting down).
      } on VoiceApiException catch (e) {
        debugPrint('$e');
        message = e.message;
        break;
      } on Object catch (e, st) {
        // Anything else (a bad manifest, a file error) used to end the pass
        // silently and leave the old "ready" on screen.
        debugPrint('voice refresh ${v.id}: $e\n$st');
        message = msgServer;
        break;
      }
      if (!ref.mounted) return;
    }
    if (ref.mounted) state = state.copyWith(message: () => message);
  }

  Future<void> _refreshOne(VoiceApi api, LocalVoice v) async {
    RemoteVoice remote;
    try {
      remote = await api.getVoice(v.id);
    } on VoiceApiException catch (e) {
      if (e.status != 404) rethrow;
      remote = RemoteVoice(id: v.id, name: v.name, status: VoiceStatus.failed, error: e.message);
    }
    var cur = _update(v.id, (x) => x.copyWith(status: remote.status, error: () => remote.error));
    if (remote.status != VoiceStatus.ready) return;

    final catalog = ref.read(catalogProvider).catalog;
    final requested = {...cur.requested};
    final manifests = <RenderManifest>[];
    // Renders are requested for the free tales; the clips of other tales are
    // taken once the server rendered them (e.g. by an admin job).
    for (final tale in catalog.tales) {
      final script = tale.script();
      if (tale.free && requested[tale.id] != script.sha256) {
        await api.requestRender(v.id, tale.id, script.lengthMin);
        requested[tale.id] = script.sha256;
        cur = _update(v.id, (x) => x.copyWith(requested: {...requested}));
      }
      final m = await api.manifest(v.id, tale.id, script.lengthMin);
      if (m != null && (tale.free || isRendered(m))) manifests.add(m);
    }

    final root = ref.read(voicesDirProvider);
    if (root == null) return;
    final dir = Directory('$root/${v.id}');
    final sizes = await _localSizes(dir);
    var (done, total) = clipProgress(manifests, sizes.keys.toSet());
    _update(v.id, (x) => x.copyWith(done: done, total: total));
    for (final (key, clip) in planClipDownloads(manifests, sizes)) {
      await api.downloadClip(clip, '${dir.path}/$key.m4a');
      sizes[key] = clip.bytes;
      (done, total) = clipProgress(manifests, sizes.keys.toSet());
      _update(v.id, (x) => x.copyWith(done: done, total: total));
    }
  }

  void _mergeHousehold(List<RemoteVoice> remote) {
    if (!ref.mounted) return;
    final next = mergeHouseholdVoices(state.voices, remote);
    final gone = state.voices.where((v) => !next.contains(v)).map((v) => v.id).toSet();
    if (gone.isEmpty && next.length == state.voices.length) return;
    _save(next);
    for (final id in gone) {
      unawaited(_deleteClips(id));
    }
    final selected = ref.read(settingsProvider).voiceId;
    if (gone.contains(selected) && selected != bundledVoice.id) {
      ref.read(settingsProvider.notifier).update((s) => s.copyWith(voiceId: systemVoiceId));
    }
  }

  Future<void> _deleteClips(String id) async {
    final dir = ref.read(voicesDirProvider);
    if (dir == null) return;
    final d = Directory('$dir/$id');
    if (await d.exists()) await d.delete(recursive: true);
  }

  static Future<Map<String, int>> _localSizes(Directory dir) async {
    final out = <String, int>{};
    if (!await dir.exists()) return out;
    await for (final e in dir.list()) {
      final name = e.uri.pathSegments.last;
      if (e is File && name.endsWith('.m4a')) {
        out[name.substring(0, name.length - 4)] = await e.length();
      }
    }
    return out;
  }

  LocalVoice _update(String id, LocalVoice Function(LocalVoice) f) {
    if (!ref.mounted) throw _VoiceGone();
    LocalVoice? out;
    final next = [
      for (final v in state.voices)
        if (v.id == id) out = f(v) else v,
    ];
    if (out == null) throw _VoiceGone();
    _save(next);
    return out;
  }

  void _save(List<LocalVoice> voices) {
    state = state.copyWith(voices: voices);
    ref
        .read(databaseProvider)
        .writeValue(parentVoicesKey, jsonEncode([for (final v in voices) v.toJson()]));
  }
}

class _VoiceGone implements Exception {}
