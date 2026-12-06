import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'field_types.dart';
import 'models.dart';
import 'signing_api.dart';
import 'value_format.dart';

/// The signer's flow in four steps.
enum SigningStep { intro, fill, review }

/// Where the autosave stands: [offline] means writes are waiting and being
/// retried.
enum SaveState { idle, saving, offline }

/// A picture or file the signer chose for a field. [preview] holds the bytes
/// while they are known on this device; after a reload they are fetched from
/// the server on demand.
class UploadedValue {
  const UploadedValue({this.preview, this.fileName, this.method, this.isImage = true});

  final Uint8List? preview;
  final String? fileName;
  final SignatureMethod? method;
  final bool isImage;
}

/// How a signer who came through the inbox (a grant, which ends with their
/// signature) still gets the signed file: through their account.
class AccountFinal {
  const AccountFinal({required this.available, required this.download});

  /// Whether the signed file of this party is ready in the account's inbox.
  final Future<bool> Function(String partyId) available;
  final Future<Uint8List> Function(String partyId, {bool certificate}) download;
}

/// Everything the public signing page does, apart from drawing: loading the
/// link, whose turn it is, the current field, values and their autosave
/// (with retries), consent, finishing and declining.
///
/// Nothing is stored on the device: values live in memory and on the server.
/// The token never leaves the [PublicSigningApi].
class PublicSigningController extends ChangeNotifier {
  PublicSigningController({
    required this.api,
    this.pollInterval = const Duration(seconds: 20),
    this.resultPollInterval = const Duration(seconds: 4),
    this.heartbeatInterval = const Duration(seconds: 45),
    this.accountFinal,
    this.saveDelay = const Duration(milliseconds: 600),
    this.retryBase = const Duration(seconds: 1),
    this.retryMax = const Duration(seconds: 30),
    String? sessionId,
    DateTime Function()? now,
  }) : sessionId = sessionId ?? _generateSessionId(),
       _now = now ?? DateTime.now {
    api.sessionId = this.sessionId;
  }

  static String _generateSessionId() {
    math.Random random;
    try {
      random = math.Random.secure();
    } catch (_) {
      random = math.Random();
    }
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  final PublicSigningApi api;

  /// Unique session id sent as `X-Sign-Session` on all public signing requests.
  final String sessionId;

  /// The fallback for the signed file when the link itself no longer answers.
  final AccountFinal? accountFinal;

  /// How often a waiting page asks whether its turn has come.
  final Duration pollInterval;

  /// How often a finished page asks whether the signed file is ready.
  final Duration resultPollInterval;

  /// How often an active signer renews their session lease.
  final Duration heartbeatInterval;

  /// Quiet time after the last keystroke before a value is saved.
  final Duration saveDelay;
  final Duration retryBase;
  final Duration retryMax;
  final DateTime Function() _now;

  bool _disposed = false;

  // Loading

  bool isLoading = true;

  /// Why the link could not be opened (or reloaded).
  SigningException? loadError;
  PublicSigningView? view;

  PublicSigningState get state => view?.state ?? PublicSigningState.locked;

  /// Fields to fill in, in reading order.
  List<SigningField> fields = const <SigningField>[];

  /// Own fields that are not filled in by the signer (headings, locked
  /// values), drawn as they are.
  List<SigningField> fixedFields = const <SigningField>[];

  /// Other parties' fields that already carry a value, drawn read-only.
  List<SigningField> othersFields = const <SigningField>[];

  Future<void> start() async {
    await load();
  }

  Future<void> load({bool quiet = false}) async {
    if (!quiet) {
      isLoading = true;
      loadError = null;
      _notify();
    }
    try {
      final next = await api.view();
      if (_disposed) return;
      loadError = null;
      _ingest(next);
    } on SigningException catch (error) {
      if (_disposed) return;
      if (!quiet || view == null) loadError = error;
      // A grant dies with the party's signature: the page stays on what it knows.
      if (view != null && error.kind == SigningErrorKind.notFound) _linkEnded = true;
      _offline = error.isNetwork;
    } finally {
      if (!_disposed) {
        isLoading = false;
        _notify();
      }
    }
  }

  bool _linkEnded = false;

  /// True after a refresh that could not reach the server.
  bool get isOffline => _offline || saveState == SaveState.offline;
  bool _offline = false;

  void _ingest(PublicSigningView next) {
    final first = view == null;
    final previousState = view?.state;
    view = next;
    _offline = false;
    final own = next.ownFields;
    fixedFields = own.where((field) => field.readonly || !FieldTypes.of(field.type).signerFillable).toList(growable: false);
    fields = _readingOrder(own.where((field) => !field.readonly && FieldTypes.of(field.type).signerFillable));
    othersFields = next.otherFields.where((field) => field.value != null).toList(growable: false);

    if (next.state == PublicSigningState.ready) {
      _readValues(next);
      if (first || previousState != PublicSigningState.ready) {
        step = next.party.consentedAt == null ? SigningStep.intro : SigningStep.fill;
        activeIndex = _firstOpen();
        if (step == SigningStep.fill && fields.isEmpty) step = SigningStep.review;
        if (step == SigningStep.fill && _firstOpenOrNull() == null && fields.isNotEmpty) step = SigningStep.review;
        if (next.party.consentedAt != null) _queueTodayDefaults(next);
      }
    }
    _syncPolling();
    if (next.state == PublicSigningState.completed) unawaited(_afterCompleted());
  }

  static List<SigningField> _readingOrder(Iterable<SigningField> source) {
    int page(SigningField f) => f.areas.isEmpty ? 0 : f.areas.first.page;
    double top(SigningField f) => f.areas.isEmpty ? 0 : f.areas.first.y;
    double left(SigningField f) => f.areas.isEmpty ? 0 : f.areas.first.x;
    final byTop = source.toList()
      ..sort((a, b) {
        final byPage = page(a).compareTo(page(b));
        if (byPage != 0) return byPage;
        final byY = top(a).compareTo(top(b));
        return byY != 0 ? byY : a.position.compareTo(b.position);
      });
    // Boxes within 1.5 % of the page height of the line's first box share the
    // line and are read from left to right.
    final ordered = <SigningField>[];
    var line = <SigningField>[];
    void endLine() {
      line.sort((a, b) => left(a).compareTo(left(b)));
      ordered.addAll(line);
      line = <SigningField>[];
    }

    for (final field in byTop) {
      if (line.isNotEmpty && (page(field) != page(line.first) || top(field) - top(line.first) > 0.015)) endLine();
      line.add(field);
    }
    endLine();
    return List<SigningField>.unmodifiable(ordered);
  }

  // Steps and the current field

  SigningStep step = SigningStep.intro;
  int activeIndex = 0;

  SigningField? get active => fields.isEmpty ? null : fields[activeIndex.clamp(0, fields.length - 1)];

  int get fieldCount => fields.length;

  /// Fields with a value (or optional and left empty counts as not done).
  int get filledCount => fields.where((field) => !_isEmpty(field)).length;

  void go(int index) {
    if (fields.isEmpty) return;
    activeIndex = index.clamp(0, fields.length - 1);
    step = SigningStep.fill;
    _notify();
  }

  void goToField(String fieldId) {
    final index = fields.indexWhere((field) => field.id == fieldId);
    if (index >= 0) go(index);
  }

  /// Next field, or the review after the last one. Stays put (and shows why)
  /// when the current value isn't acceptable.
  bool next() {
    final field = active;
    if (field != null && issueFor(field) != null) {
      _attempted.add(field.id);
      _notify();
      return false;
    }
    if (activeIndex >= fields.length - 1) {
      step = SigningStep.review;
    } else {
      activeIndex++;
    }
    _notify();
    return true;
  }

  void back() {
    if (step == SigningStep.review) {
      step = fields.isEmpty ? SigningStep.intro : SigningStep.fill;
      activeIndex = fields.isEmpty ? 0 : fields.length - 1;
    } else if (activeIndex > 0) {
      activeIndex--;
    }
    _notify();
  }

  bool get canGoBack => step == SigningStep.review ? fields.isNotEmpty : activeIndex > 0;

  /// Skipping is for optional fields without a value.
  bool get canSkip {
    final field = active;
    return field != null && !field.required;
  }

  void backToFields() {
    if (fields.isEmpty) return;
    reviewFromProfile = false;
    step = SigningStep.fill;
    _notify();
  }

  int _firstOpen() => _firstOpenOrNull() ?? 0;

  int? _firstOpenOrNull() {
    for (var index = 0; index < fields.length; index++) {
      if (issueFor(fields[index]) != null || (_isEmpty(fields[index]) && fields[index].required)) return index;
    }
    return null;
  }

  // Values

  /// Fields filled in from the signer's profile; the mark goes when they
  /// change the value.
  final Set<String> profileFilled = <String>{};

  /// The review step was reached straight after the consent because the
  /// profile filled everything in.
  bool reviewFromProfile = false;

  /// Reloads the view after the server filled [fieldIds] from the profile, so
  /// the values show up, and marks them.
  Future<void> applyProfileFill(List<String> fieldIds) async {
    await load(quiet: true);
    if (_disposed) return;
    profileFilled
      ..clear()
      ..addAll(fieldIds.where((id) => fields.any((field) => field.id == id)));
    _notify();
  }

  final Map<String, Object?> values = <String, Object?>{};
  final Set<String> _touched = <String>{};
  final Set<String> _attempted = <String>{};

  /// Fields the server reported as empty on finishing.
  Set<String> missingIds = <String>{};

  /// What the server said about a value it refused.
  final Map<String, String> fieldErrors = <String, String>{};

  void _readValues(PublicSigningView source) {
    for (final field in fields) {
      if (_dirty.containsKey(field.id) || _uploads.containsKey(field.id)) continue;
      final stored = source.valueOf(field.id);
      if (stored == null) {
        values.remove(field.id);
      } else if (stored.hasFile) {
        final old = values[field.id];
        values[field.id] = UploadedValue(
          preview: old is UploadedValue ? old.preview : null,
          fileName: stored.fileName,
          method: stored.method,
          isImage: FieldTypes.of(field.type).imageAccept || FieldTypes.of(field.type).needsPad,
        );
      } else {
        values[field.id] = stored.value;
      }
    }
  }

  bool _isEmpty(SigningField field) => FieldTypes.of(field.type).isEmpty(values[field.id]);

  Object? valueOf(String fieldId) => values[fieldId];

  /// The problem with the field's value, or null. Empty required: a problem.
  ValueIssue? issueFor(SigningField field) => FieldTypes.of(field.type).validate(field, values[field.id]);

  /// The issue to show now: after the signer left the field or tried to go on.
  ValueIssue? visibleIssue(SigningField field) {
    final issue = issueFor(field);
    if (issue == null) return null;
    if (_attempted.contains(field.id) || missingIds.contains(field.id)) return issue;
    if (issue.code == ValueIssueCode.required) return null;
    return _touched.contains(field.id) ? issue : null;
  }

  void touch(SigningField field) {
    if (_touched.add(field.id)) _notify();
  }

  /// Required fields that are empty or wrong, in reading order.
  List<SigningField> get problems => fields.where((field) => issueFor(field) != null).toList(growable: false);

  /// Optional fields left empty.
  List<SigningField> get skipped => fields.where((field) => !field.required && _isEmpty(field)).toList(growable: false);

  /// A typed or picked value. It is saved after a short pause, or at once
  /// with [immediate] (choices, checkboxes).
  void setValue(SigningField field, Object? raw, {bool immediate = false}) {
    final spec = FieldTypes.of(field.type);
    final value = raw == null ? null : spec.normalize(field.prefs, raw);
    profileFilled.remove(field.id);
    if (spec.isEmpty(value)) {
      values.remove(field.id);
    } else {
      values[field.id] = value;
    }
    fieldErrors.remove(field.id);
    missingIds.remove(field.id);
    final sendable = spec.isEmpty(value) ? null : value;
    if (sendable != null && spec.validate(field.copyWith(required: false), sendable) != null) {
      // Not valid yet (a half-typed phone number): keep it here, save later.
      _dirty.remove(field.id);
      _notify();
      return;
    }
    _dirty[field.id] = _Pending(sendable, ++_version);
    _notify();
    _schedule(immediate);
  }

  /// Takes a picture or file for the field and saves it at once.
  void setUpload(
    SigningField field, {
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/png',
    SignatureMethod? method,
    String? typedText,
  }) {
    final spec = FieldTypes.of(field.type);
    profileFilled.remove(field.id);
    values[field.id] = UploadedValue(preview: bytes, fileName: fileName, method: method, isImage: spec.needsPad || spec.imageAccept);
    _images.remove(field.id);
    fieldErrors.remove(field.id);
    missingIds.remove(field.id);
    _dirty.remove(field.id);
    _uploads[field.id] = _Upload(bytes, fileName, contentType, method, typedText, ++_version);
    _notify();
    _schedule(true);
  }

  void clearValue(SigningField field) => setValue(field, null, immediate: true);

  /// Whole-document fill for initials: the signature the signer just made.
  bool get hasEmptyInitials => fields.any((field) => field.type == FieldType.initials && _isEmpty(field));

  // Autosave

  final Map<String, _Pending> _dirty = <String, _Pending>{};
  final Map<String, _Upload> _uploads = <String, _Upload>{};
  int _version = 0;
  Timer? _saveTimer;
  Timer? _retryTimer;
  int _attemptCount = 0;
  Future<bool>? _draining;
  SaveState saveState = SaveState.idle;

  /// Something typed or picked has not reached the server yet.
  bool get hasUnsaved => _dirty.isNotEmpty || _uploads.isNotEmpty;

  void _schedule(bool immediate) {
    _saveTimer?.cancel();
    if (!_canWrite) return;
    if (immediate) {
      unawaited(_drain());
    } else {
      _saveTimer = Timer(saveDelay, () => unawaited(_drain()));
    }
  }

  bool get _canWrite => view?.state == PublicSigningState.ready && view?.party.consentedAt != null;

  /// Saves everything that is waiting. Resolves true when nothing is left,
  /// false when the server could not be reached (it keeps retrying).
  Future<bool> flush() {
    _saveTimer?.cancel();
    _retryTimer?.cancel();
    return _drain();
  }

  Future<bool> _drain() {
    final running = _draining;
    if (running != null) return running;
    final done = _runQueue().whenComplete(() => _draining = null);
    return _draining = done;
  }

  Future<bool> _runQueue() async {
    while (!_disposed && _canWrite && (_dirty.isNotEmpty || _uploads.isNotEmpty)) {
      saveState = SaveState.saving;
      _notify();
      final String id;
      final bool isUpload;
      if (_uploads.isNotEmpty) {
        id = _uploads.keys.first;
        isUpload = true;
      } else {
        id = _dirty.keys.first;
        isUpload = false;
      }
      try {
        if (isUpload) {
          final job = _uploads[id]!;
          await api.uploadValue(id, bytes: job.bytes, fileName: job.fileName, contentType: job.contentType, method: job.method, typedText: job.typedText);
          if (_uploads[id]?.version == job.version) _uploads.remove(id);
        } else {
          final job = _dirty[id]!;
          await api.saveValue(id, job.value);
          if (_dirty[id]?.version == job.version) _dirty.remove(id);
        }
        _attemptCount = 0;
      } on SigningException catch (error) {
        if (_disposed) return false;
        if (!await _handleSaveFailure(id, isUpload, error)) return false;
      }
    }
    if (_disposed) return false;
    _attemptCount = 0;
    saveState = SaveState.idle;
    _notify();
    return !hasUnsaved;
  }

  bool _isTakenOver(SigningException error) =>
      error.kind == SigningErrorKind.inProgress || (error.kind == SigningErrorKind.conflict && error.code == 'ALREADY_COMPLETED');

  void _handleTakenOver(SigningException error) {
    _dirty.clear();
    _uploads.clear();
    saveState = SaveState.idle;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _poll?.cancel();
    _poll = null;
    actionError = error;
    loadError = error;
    view = null;
  }

  /// Returns true when the queue can go on with the next job.
  Future<bool> _handleSaveFailure(String id, bool isUpload, SigningException error) async {
    if (_isTakenOver(error)) {
      _handleTakenOver(error);
      _notify();
      return false;
    }
    switch (error.kind) {
      case SigningErrorKind.invalid:
        // The server refused this value: tell the signer, drop the job.
        fieldErrors[id] = error.message;
        if (isUpload) {
          _uploads.remove(id);
          values.remove(id);
        } else {
          _dirty.remove(id);
        }
        return true;
      case SigningErrorKind.inProgress:
        _handleTakenOver(error);
        _notify();
        return false;
      case SigningErrorKind.conflict:
      case SigningErrorKind.notFound:
      case SigningErrorKind.expired:
        // The document moved on (closed, link replaced).
        _dirty.clear();
        _uploads.clear();
        saveState = SaveState.idle;
        unawaited(load(quiet: true));
        return false;
      case SigningErrorKind.network:
      case SigningErrorKind.rateLimited:
      case SigningErrorKind.unauthorized:
      case SigningErrorKind.server:
        saveState = SaveState.offline;
        _scheduleRetry(error.retryAfter);
        _notify();
        return false;
    }
  }

  void _scheduleRetry(Duration? hint) {
    _attemptCount++;
    final backoff = retryBase * math.pow(2, math.min(_attemptCount - 1, 8)).toInt();
    var wait = backoff > retryMax ? retryMax : backoff;
    if (hint != null && hint > wait) wait = hint;
    _retryTimer?.cancel();
    _retryTimer = Timer(wait, () => unawaited(_drain()));
  }

  /// Tries the waiting writes right now (the "try again" button).
  Future<bool> retryNow() {
    _retryTimer?.cancel();
    return _drain();
  }

  // Dates that start as today

  void _queueTodayDefaults(PublicSigningView source) {
    for (final field in fields) {
      if (field.type != FieldType.date || !field.prefs.defaultToday) continue;
      if (source.valueOf(field.id) != null || values.containsKey(field.id)) continue;
      values[field.id] = toSigningIsoDate(_now());
      _dirty[field.id] = _Pending(values[field.id], ++_version);
    }
    if (_dirty.isNotEmpty) _schedule(true);
  }

  // Consent

  bool isConsenting = false;

  /// Set once the language of the document has been applied to the page.
  bool languageApplied = false;

  /// The error of the last consent, finish or decline attempt.
  SigningException? actionError;

  Future<bool> consent(String name, {String? timezone, int? tzOffsetMinutes}) async {
    if (isConsenting) return false;
    isConsenting = true;
    actionError = null;
    _notify();
    try {
      await api.consent(signerName: name.trim(), timezone: timezone, tzOffsetMinutes: tzOffsetMinutes);
      await load(quiet: true);
      if (_disposed) return false;
      final current = view;
      if (current == null || current.party.consentedAt == null) return false;
      step = fields.isEmpty ? SigningStep.review : SigningStep.fill;
      activeIndex = _firstOpen();
      if (profileFilled.isNotEmpty && fields.isNotEmpty && _firstOpenOrNull() == null) {
        step = SigningStep.review;
        reviewFromProfile = true;
      }
      _queueTodayDefaults(current);
      return true;
    } on SigningException catch (error) {
      if (_isTakenOver(error)) {
        _handleTakenOver(error);
      } else {
        actionError = error;
      }
      return false;
    } finally {
      isConsenting = false;
      _notify();
    }
  }

  /// The name the signer typed at consent, to suggest for the signature.
  String get signerName => view?.party.signerName ?? '';

  // Finish and decline

  bool isFinishing = false;

  Future<void> finish() async {
    if (isFinishing) return;
    final open = problems;
    if (open.isNotEmpty) {
      missingIds = <String>{for (final field in open) field.id};
      _notify();
      return;
    }
    isFinishing = true;
    actionError = null;
    _notify();
    try {
      final saved = await flush();
      if (!saved) {
        actionError ??= const SigningException(SigningErrorKind.network);
        return;
      }
      final after = await api.complete();
      await load(quiet: true);
      // A grant ends with the signature, so the reload above can find nothing; the answer of complete() stands.
      final current = view;
      if (after == PublicSigningState.completed && current != null && current.state != PublicSigningState.completed) {
        _ingest(PublicSigningView(
          state: PublicSigningState.completed,
          document: current.document,
          party: current.party,
          progress: PublicProgress(done: math.min(current.progress.total, current.progress.done + 1), total: current.progress.total),
          fields: current.fields,
          myValues: current.myValues,
          savedNodeId: current.savedNodeId,
        ));
      }
    } on SigningException catch (error) {
      if (error.fieldIds.isNotEmpty) {
        missingIds = error.fieldIds.toSet();
        final first = fields.indexWhere((field) => missingIds.contains(field.id));
        if (first >= 0) go(first);
        actionError = error;
      } else if (_isTakenOver(error)) {
        _handleTakenOver(error);
      } else if (error.kind == SigningErrorKind.conflict) {
        await load(quiet: true);
        actionError = error;
      } else {
        actionError = error;
      }
    } finally {
      isFinishing = false;
      _notify();
    }
  }

  bool isDeclining = false;

  Future<bool> decline(String reason) async {
    if (isDeclining) return false;
    isDeclining = true;
    actionError = null;
    _notify();
    try {
      await api.decline(reason: reason);
      _dirty.clear();
      _uploads.clear();
      await load(quiet: true);
      return true;
    } on SigningException catch (error) {
      if (_isTakenOver(error)) {
        _handleTakenOver(error);
      } else {
        actionError = error;
        if (error.kind == SigningErrorKind.conflict) await load(quiet: true);
      }
      return false;
    } finally {
      isDeclining = false;
      _notify();
    }
  }

  void dismissActionError() {
    actionError = null;
    _notify();
  }

  // After finishing

  /// The signed file can be downloaded.
  bool finalReady = false;

  /// Other signers have not finished yet.
  bool get othersPending {
    final progress = view?.progress;
    if (progress == null || progress.total == 0) return false;
    return progress.done < progress.total;
  }

  /// How many signers have finished and how many there are (no names).
  PublicProgress get progress => view?.progress ?? const PublicProgress();

  bool _resultPending = false;

  Future<void> _afterCompleted() async {
    if (_resultPending || finalReady) return;
    _resultPending = true;
    try {
      if (_linkEnded && accountFinal != null) {
        finalReady = await _accountAvailable();
      } else {
        finalReady = await api.finalAvailable();
      }
    } on SigningException catch (error) {
      finalReady = false;
      if (error.kind == SigningErrorKind.notFound && accountFinal != null) {
        _linkEnded = true;
        finalReady = await _accountAvailable();
      }
    } finally {
      _resultPending = false;
    }
    _syncPolling();
    _notify();
  }

  Future<bool> _accountAvailable() async {
    final partyId = view?.party.id;
    if (partyId == null || partyId.isEmpty) return false;
    try {
      return await accountFinal!.available(partyId);
    } catch (_) {
      return false;
    }
  }

  /// The signed file; with [certificate] false the appended signature pages
  /// (certificate and audit trail) are left out.
  Future<Uint8List> downloadFinal({bool certificate = true}) {
    final partyId = view?.party.id;
    if (_linkEnded && accountFinal != null && partyId != null) return accountFinal!.download(partyId, certificate: certificate);
    return api.finalPdf(certificate: certificate);
  }

  /// How many other signers go first (a number, never their names).
  int get waitingCount => view?.turn.waitingCount ?? 0;

  // The PDF and pictures

  Uint8List? pdfBytes;
  bool pdfFailed = false;
  bool _pdfLoading = false;

  Future<void> ensurePdf() async {
    if (pdfBytes != null || _pdfLoading) return;
    _pdfLoading = true;
    pdfFailed = false;
    try {
      pdfBytes = await api.pdf();
    } on SigningException {
      pdfFailed = true;
    } finally {
      _pdfLoading = false;
      _notify();
    }
  }

  final Map<String, Future<Uint8List>> _images = <String, Future<Uint8List>>{};

  /// The picture a field holds (own, after a reload, or another party's).
  Future<Uint8List> imageFor(String fieldId) {
    final own = values[fieldId];
    if (own is UploadedValue && own.preview != null) return Future<Uint8List>.value(own.preview);
    return _images.putIfAbsent(fieldId, () => api.valueImage(fieldId));
  }

  // Polling and lease heartbeat

  Timer? _poll;
  Timer? _heartbeatTimer;

  /// While waiting: whether the turn has come. After finishing: whether the
  /// others have, and the signed file is ready. While signing: keep the
  /// session lease alive.
  void _syncPolling() {
    final current = view?.state;
    final Duration? every;
    if (current == PublicSigningState.waiting) {
      every = pollInterval;
    } else if (current == PublicSigningState.completed && !finalReady) {
      every = othersPending ? pollInterval * 2 : resultPollInterval;
    } else {
      every = null;
    }
    _poll?.cancel();
    _poll = every == null ? null : Timer.periodic(every, (_) => unawaited(_refresh()));

    if (current == PublicSigningState.ready && !_disposed && loadError == null) {
      _heartbeatTimer ??= Timer.periodic(heartbeatInterval, (_) => unawaited(_sendHeartbeat()));
    } else {
      _heartbeatTimer?.cancel();
      _heartbeatTimer = null;
    }
  }

  Future<void> _sendHeartbeat() async {
    if (_disposed || view?.state != PublicSigningState.ready) return;
    try {
      await api.heartbeat();
    } on SigningException catch (error) {
      if (_disposed) return;
      if (_isTakenOver(error)) {
        _handleTakenOver(error);
        _notify();
      }
    }
  }

  Future<void> _refresh() async {
    if (_disposed) return;
    if (_linkEnded && view?.state == PublicSigningState.completed) {
      await _afterCompleted();
      return;
    }
    await load(quiet: true);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    final shouldRelease = view?.state == PublicSigningState.ready;
    _disposed = true;
    _saveTimer?.cancel();
    _retryTimer?.cancel();
    _poll?.cancel();
    _heartbeatTimer?.cancel();
    if (shouldRelease) {
      unawaited(api.release().catchError((Object _) {}));
    }
    super.dispose();
  }
}

class _Pending {
  const _Pending(this.value, this.version);

  final Object? value;
  final int version;
}

class _Upload {
  const _Upload(this.bytes, this.fileName, this.contentType, this.method, this.typedText, this.version);

  final Uint8List bytes;
  final String fileName;
  final String contentType;
  final SignatureMethod? method;
  final String? typedText;
  final int version;
}
