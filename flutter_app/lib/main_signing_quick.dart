part of 'main.dart';

// Quick sign: the owner signs a file of their own without parties or links.
// It is the editor's draft machinery with a simpler frame: the same state,
// pages, boxes, palette and detection (which runs by itself on opening and
// finds what the editor finds). Found boxes are filled at once (the saved
// signature and initials, today, the name); a place, other text or a check
// box is filled by tapping it. One request signs whatever is filled
// (POST /documents/:id/quick-sign); empty boxes stay blank. The signed copy
// is sealed, audited and saved beside the original like any signed document.

/// Makes [node] a draft and opens quick sign on it.
Future<void> startQuickSign(BuildContext context, NeoCloudController controller, FileNode node) async {
  final navigator = Navigator.of(context);
  final detail = await _makeSigningDraft(context, controller, node);
  if (detail == null) return;
  await navigator.push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => QuickSignPage(controller: controller, detail: detail),
    ),
  );
}

/// Uploads a file from the device into [folderId] and quick-signs it.
Future<void> _uploadAndQuickSign(BuildContext context, NeoCloudController controller, String folderId) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final picked = await FilePicker.platform.pickFiles(withData: true);
  final file = picked?.files.single;
  final bytes = file?.bytes;
  if (file == null || bytes == null || !context.mounted) return;
  if (!signableKindOf(file.name, null).isSignable) {
    messenger?.showSnackBar(SnackBar(content: Text(appStrings.signingUnsupportedFile)));
    return;
  }
  try {
    messenger?.showSnackBar(SnackBar(content: Text(appStrings.signingQuickUploading), duration: const Duration(seconds: 30)));
    final node = await controller.client.uploadSmall(folderId, file.name, bytes, conflict: 'rename');
    messenger?.hideCurrentSnackBar();
    if (context.mounted) await startQuickSign(context, controller, node);
  } catch (error) {
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(content: Text(controller.friendlyError(error))));
  }
}

class QuickSignPage extends StatefulWidget {
  const QuickSignPage({super.key, required this.controller, required this.detail, this.pagesBuilder = _pdfPagesBuilder});

  final NeoCloudController controller;

  /// A fresh draft of the file; it is deleted again when the page is left
  /// without signing.
  final SigningDetail detail;
  final SigningPagesBuilder pagesBuilder;

  @override
  State<QuickSignPage> createState() => _QuickSignPageState();
}

class _QuickSignPageState extends State<QuickSignPage> with _DraftPages<QuickSignPage> {
  late final SigningEditorState _state;
  final SigningPageController _pages = SigningPageController();
  final FocusNode _pagesFocus = FocusNode(debugLabel: 'quick-sign-pages');
  final TextEditingController _name = TextEditingController();
  final Map<SavedKind, QuickSignPicture> _pictures = <SavedKind, QuickSignPicture>{};
  final Map<String, Future<Uint8List>> _savedBytes = <String, Future<Uint8List>>{};

  /// What was typed into text boxes, and the ticked check boxes, by field id.
  final Map<String, String> _texts = <String, String>{};
  final Set<String> _ticked = <String>{};
  final DateTime _today = DateTime.now();
  List<ProfileImage> _saved = const <ProfileImage>[];
  bool _busy = false;
  bool _signed = false;

  NeoCloudController get _controller => widget.controller;

  @override
  NeoCloudController get draftController => widget.controller;
  @override
  SigningEditorState get draftState => _state;
  @override
  SigningPageController get draftPages => _pages;
  SigningDocument get _document => widget.detail.document;
  String get _isoToday => toSigningIsoDate(_today);
  String get _dateFormat => DateFormats.defaultFor(_document.locale);
  String get _signedName => '${_document.title} (${_document.locale == 'de' ? 'signiert' : 'signed'}).pdf';

  static SavedKind? _kindOf(FieldType type) => switch (type) {
    FieldType.signature => SavedKind.signature,
    FieldType.initials => SavedKind.initials,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _state = SigningEditorState(api: _controller.signing, detail: widget.detail, partyName: (number) => appStrings.signingPartyDefaultName('$number'));
    final me = _controller.user;
    _name.text = me == null ? '' : ((me.displayName ?? '').trim().isEmpty ? me.username : me.displayName!.trim());
    watchDraftPdf();
    // Finding the fields and loading the saved pictures run side by side;
    // boxes show their picture as soon as it is there.
    unawaited(_state.detectIfEmpty(roles: quickSignRoles));
    unawaited(_loadProfile());
  }

  @override
  void dispose() {
    unwatchDraftPdf();
    // The draft was only made for this page: whatever is still being saved
    // goes out first, then an unsigned draft is deleted.
    final api = _controller.signing;
    final id = _document.id;
    final signed = _signed;
    unawaited(
      _state.flush().whenComplete(() async {
        _state.dispose();
        if (signed) return;
        try {
          await api.delete(id);
        } catch (_) {
          // It stays in the list as a draft.
        }
      }),
    );
    _pages.dispose();
    _pagesFocus.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    try {
      await _state.detectFields(roles: quickSignRoles);
    } catch (error) {
      if (mounted) _toast(signingErrorText(_controller, error, appStrings.signingLoadFailed));
    }
  }

  /// The saved pictures, and the default ones ready to use.
  Future<void> _loadProfile() async {
    try {
      final profile = await _controller.signingAccount.profile();
      if (!mounted) return;
      if (profile.displayName.trim().isNotEmpty) _name.text = profile.displayName.trim();
      setState(() => _saved = profile.signatures);
      for (final kind in SavedKind.values) {
        final images = profile.imagesOf(kind);
        if (images.isEmpty || _pictures.containsKey(kind)) continue;
        final image = images.firstWhere((image) => image.isDefault, orElse: () => images.first);
        await _useSaved(image);
      }
    } catch (_) {
      // Without the profile the signer simply draws.
    }
  }

  Future<Uint8List> _bytesOf(String imageId) => _savedBytes.putIfAbsent(imageId, () => _controller.signingAccount.imageBytes(imageId));

  Future<void> _useSaved(ProfileImage image) async {
    final png = await _bytesOf(image.id);
    if (mounted) setState(() => _pictures[image.kind] = QuickSignPicture(png: png, method: image.method ?? SignatureMethod.drawn, imageId: image.id));
  }

  // What each box carries

  String? _roleOf(SigningField field) => _state.detectedRoles[field.id];

  String _textOf(SigningField field) => _texts[field.id] ?? (quickTextIsName(_roleOf(field)) ? _name.text.trim() : '');

  bool _filled(SigningField field) => switch (field.type) {
    FieldType.signature || FieldType.initials => _pictures.containsKey(_kindOf(field.type)),
    FieldType.date => true,
    FieldType.text => _textOf(field).isNotEmpty,
    FieldType.checkbox => _ticked.contains(field.id),
    _ => false,
  };

  /// The boxes in page order, top to bottom.
  List<SigningField> get _ordered {
    final fields = List<SigningField>.of(_state.fields);
    fields.sort((a, b) {
      final x = a.areas.first, y = b.areas.first;
      return x.page != y.page ? x.page.compareTo(y.page) : (x.y != y.y ? x.y.compareTo(y.y) : x.x.compareTo(y.x));
    });
    return fields;
  }

  /// Selects the next empty box after the selected one and turns to it.
  void _next() {
    final empty = _ordered.where((field) => !_filled(field)).toList();
    if (empty.isEmpty) return;
    final at = empty.indexWhere((field) => field.id == _state.selectedId);
    final field = empty[(at + 1) % empty.length];
    _state.select(field.id);
    unawaited(_pages.scrollToPage(field.areas.first.page));
  }

  /// A tap on a box: a check box ticks or unticks, a signature without a
  /// picture asks for one. Text is typed in the bar above the pages.
  void _onBoxTap(SigningField field) {
    final kind = _kindOf(field.type);
    if (field.type == FieldType.checkbox) {
      setState(() => _ticked.contains(field.id) ? _ticked.remove(field.id) : _ticked.add(field.id));
    } else if (kind != null && !_pictures.containsKey(kind)) {
      unawaited(_choosePicture(kind));
    }
  }

  /// A saved picture, or a new one drawn (and, if wanted, kept).
  Future<void> _choosePicture(SavedKind kind) async {
    final saved = _saved.where((image) => image.kind == kind).toList();
    if (saved.isNotEmpty) {
      final choice = await showAdaptiveSheet<String>(
        context: context,
        builder: (dialogContext) => _AdaptiveDialog(
          title: Text(kind == SavedKind.initials ? appStrings.signingQuickYourInitials : appStrings.signingQuickYourSignature),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final image in saved)
                  ListTile(
                    key: ValueKey<String>('quick-saved-${image.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: _PaperTile(height: 44, child: _SavedPicture(bytes: _bytesOf(image.id))),
                    title: Text(image.label ?? appStrings.signingProfileUnnamed),
                    subtitle: image.isDefault ? Text(appStrings.signingProfileDefault) : null,
                    onTap: () => Navigator.of(dialogContext).pop(image.id),
                  ),
                ListTile(
                  key: const ValueKey<String>('quick-draw-new'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.draw_outlined),
                  title: Text(appStrings.signingQuickDrawNew),
                  onTap: () => Navigator.of(dialogContext).pop(''),
                ),
              ],
            ),
          ),
          actions: <Widget>[TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(appStrings.cancel))],
        ),
      );
      if (choice == null || !mounted) return;
      if (choice.isNotEmpty) return _useSaved(saved.firstWhere((image) => image.id == choice));
    }
    await _drawPicture(kind);
  }

  Future<void> _drawPicture(SavedKind kind) async {
    final result = await showSignatureDialog(context, initials: kind == SavedKind.initials, useSavedStore: false, initialName: _name.text.trim());
    if (result == null || !mounted) return;
    var picture = QuickSignPicture(png: result.png, method: result.method, typedText: result.typedText);
    setState(() => _pictures[kind] = picture);
    if (_saved.where((image) => image.kind == kind).length >= _profileImageCap) return;
    final keep = await showAdaptiveSheet<bool>(
      context: context,
      builder: (dialogContext) => _AdaptiveDialog(
        title: Text(appStrings.signingQuickKeepTitle),
        content: Text(appStrings.signingQuickKeepBody, style: TextStyle(color: _textSecondary, height: 1.45)),
        actions: <Widget>[
          TextButton(key: const ValueKey<String>('quick-keep-no'), onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(appStrings.signingQuickDontKeep)),
          FilledButton(key: const ValueKey<String>('quick-keep-yes'), onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(appStrings.signingQuickKeep)),
        ],
      ),
    );
    if (keep != true || !mounted) return;
    try {
      final first = !_saved.any((image) => image.kind == kind);
      final image = await _controller.signingAccount.addImage(result.png, kind: kind, method: result.method, label: result.typedText, makeDefault: first);
      picture = QuickSignPicture(png: result.png, method: result.method, typedText: result.typedText, imageId: image.id);
      _savedBytes[image.id] = Future<Uint8List>.value(result.png);
      if (mounted) {
        setState(() {
          _saved = <ProfileImage>[..._saved, image];
          _pictures[kind] = picture;
        });
      }
    } catch (error) {
      _toast(signingErrorText(_controller, error, _controller.friendlyError(error)));
    }
  }

  void _toast(String message) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  /// What a box shows: the picture, the text, the date or the tick it will
  /// carry; an empty one names what goes there.
  Widget _boxContent(SigningField field) {
    const muted = TextStyle(color: Color(0x99000000), fontSize: 11);
    Widget line(String text, TextStyle style) => Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: style),
      ),
    );
    final kind = _kindOf(field.type);
    if (kind != null) {
      final picture = _pictures[kind];
      if (picture != null) return Image.memory(picture.png, fit: BoxFit.contain, errorBuilder: (context, error, stack) => const SizedBox.shrink());
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(appStrings.signingQuickTapToSign, style: muted),
        ),
      );
    }
    switch (field.type) {
      case FieldType.checkbox:
        return _ticked.contains(field.id) ? const FittedBox(child: Icon(Icons.check_rounded, color: Colors.black)) : const SizedBox.expand();
      case FieldType.date:
        return line(formatSigningDate(_today, _dateFormat), const TextStyle(color: Colors.black, fontSize: 14));
      default:
        final text = _textOf(field);
        return text.isEmpty ? line(field.name.isEmpty ? appStrings.signingQuickTypeHere : field.name, muted) : line(text, const TextStyle(color: Colors.black, fontSize: 14));
    }
  }

  QuickSignField _requestField(SigningField field) {
    final kind = _kindOf(field.type);
    return QuickSignField(
      type: field.type,
      areas: field.areas,
      picture: kind == null ? null : _pictures[kind],
      value: switch (field.type) {
        FieldType.date => _isoToday,
        FieldType.text => _textOf(field),
        FieldType.checkbox => true,
        _ => null,
      },
      prefs: field.type == FieldType.date ? <String, Object?>{PrefKeys.format: _dateFormat} : null,
    );
  }

  Future<void> _sign() async {
    final name = _name.text.trim();
    if (name.isEmpty) return _toast(appStrings.signingQuickNeedName);
    // A signature box without a picture asks for one, and signing goes on
    // once it is there; other empty boxes stay blank.
    for (final field in _ordered) {
      final kind = _kindOf(field.type);
      if (kind != null && !_pictures.containsKey(kind)) {
        _state.select(field.id);
        await _choosePicture(kind);
        if (!mounted || !_pictures.containsKey(kind)) return;
      }
    }
    final fields = _ordered.where(_filled).toList();
    if (fields.isEmpty) return _toast(appStrings.signingQuickNothingPlaced);
    if (fields.length > quickSignMaxFields) return _toast(appStrings.signingQuickTooMany('$quickSignMaxFields'));
    setState(() => _busy = true);
    try {
      await _state.flush();
      final now = DateTime.now();
      final zone = RegExp(r'^[A-Za-z0-9_+\-/]{1,64}$').hasMatch(now.timeZoneName) ? now.timeZoneName : null;
      await _controller.signing.quickSign(
        _document.id,
        QuickSignRequest(signerName: name, fields: <QuickSignField>[for (final field in fields) _requestField(field)], timezone: zone, tzOffsetMinutes: now.timeZoneOffset.inMinutes),
      );
      _signed = true;
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      _controller.openSigning(_document.id);
      messenger?.showSnackBar(SnackBar(content: Text(appStrings.signingQuickDone)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast(signingErrorText(_controller, error, appStrings.signingQuickFailed));
      await _leaveIfGone();
    }
  }

  /// A failure after sending removes the document on the server; the page
  /// has nothing left to sign then.
  Future<void> _leaveIfGone() async {
    try {
      final detail = await _controller.signing.get(_document.id);
      if (detail.document.status == SigningStatus.draft) return;
    } catch (_) {
      // Gone.
    }
    _signed = true;
    if (mounted) Navigator.of(context).pop();
  }

  void _openPanel() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: _bgCard,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.82,
        child: StatefulBuilder(
          builder: (context, setSheet) => _panel(closeOnPlace: () => Navigator.of(sheetContext).pop(), refresh: () => setSheet(() {})),
        ),
      ),
    );
  }

  Widget _panel({VoidCallback? closeOnPlace, VoidCallback? refresh}) => _QuickSignPanel(
    state: _state,
    name: _name,
    pictures: _pictures,
    signedName: _signedName,
    busy: _busy,
    closeOnPlace: closeOnPlace,
    onDetect: () => unawaited(_detect()),
    onPicture: (kind) => unawaited(_choosePicture(kind).whenComplete(() => refresh?.call())),
    onNameChanged: () {
      setState(() {});
      refresh?.call();
    },
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final phone = width < 700;
    // Delete and Backspace remove the selected box while the pages have the
    // focus; typing keeps them.
    final pages = Listener(
      onPointerDown: (_) => _pagesFocus.requestFocus(),
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.delete): _state.deleteSelected,
          const SingleActivator(LogicalKeyboardKey.backspace): _state.deleteSelected,
        },
        child: Focus(
          focusNode: _pagesFocus,
          child: _PagesArea(
            state: _state,
            pages: _pages,
            pdf: draftPdf,
            error: draftPdfError,
            pagesBuilder: widget.pagesBuilder,
            boxContent: _boxContent,
            typeLabel: _QuickSignPanel.label,
            onRotate: rotateDraftPages,
            onFieldTap: _onBoxTap,
          ),
        ),
      ),
    );
    final work = ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final selected = _state.selected;
        final empty = _state.fields.where((field) => !_filled(field)).length;
        // The bar floats over the pages, so selecting a box never moves it
        // from under the pointer.
        return Column(
          children: <Widget>[
            Expanded(
              child: Stack(
                children: <Widget>[
                  Positioned.fill(child: pages),
                  if (selected != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 8,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: _QuickSelectionBar(
                            key: ValueKey<String>('quick-selection-${selected.id}'),
                            field: selected,
                            text: _textOf(selected),
                            ticked: _ticked.contains(selected.id),
                            picture: _pictures[_kindOf(selected.type)],
                            dateText: formatSigningDate(_today, _dateFormat),
                            onText: (value) => setState(() => _texts[selected.id] = value),
                            onTick: () => _onBoxTap(selected),
                            onPicture: () => unawaited(_choosePicture(_kindOf(selected.type)!)),
                            onDelete: _state.deleteSelected,
                            onDone: () => _state.select(null),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: _border),
            _QuickProgressBar(empty: empty, total: _state.fields.length, phone: phone, onNext: _next, onDetails: phone ? _openPanel : null),
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: _bgPrimary,
      appBar: AppBar(
        leading: IconButton(key: const ValueKey<String>('quick-close'), tooltip: appStrings.cancel, onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(appStrings.signingQuickTitle, style: TextStyle(color: _textMuted, fontSize: 12)),
            Text(
              _document.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: <Widget>[
          ListenableBuilder(
            listenable: _state,
            builder: (context, _) => IconButton(tooltip: appStrings.signingUndo, onPressed: _state.canUndo ? _state.undo : null, icon: const Icon(Icons.undo_rounded)),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 12),
            child: FilledButton.icon(
              key: const ValueKey<String>('quick-submit'),
              onPressed: _busy ? null : () => unawaited(_sign()),
              icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.draw_rounded, size: 18),
              label: Text(phone ? appStrings.signingQuickSubmitShort : appStrings.signingQuickSubmit),
            ),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 320,
                  child: ColoredBox(color: _bgCard, child: _panel()),
                ),
                VerticalDivider(width: 1, color: _border),
                Expanded(child: work),
              ],
            )
          : work,
    );
  }
}

/// The side panel (a sheet on phones): who signs and with what, what was
/// found, what more to place, and where the result goes.
class _QuickSignPanel extends StatelessWidget {
  const _QuickSignPanel({
    required this.state,
    required this.name,
    required this.pictures,
    required this.signedName,
    required this.busy,
    required this.onDetect,
    required this.onPicture,
    required this.onNameChanged,
    this.closeOnPlace,
  });

  final SigningEditorState state;
  final TextEditingController name;
  final Map<SavedKind, QuickSignPicture> pictures;
  final String signedName;
  final bool busy;
  final VoidCallback onDetect;
  final ValueChanged<SavedKind> onPicture;
  final VoidCallback onNameChanged;
  final VoidCallback? closeOnPlace;

  static String label(FieldType type) => type == FieldType.text ? appStrings.signingQuickNameOrText : FieldTypes.of(type).label(appStrings);

  @override
  Widget build(BuildContext context) {
    final hint = TextStyle(color: _textMuted, fontSize: 12.5, height: 1.4);
    return ListView(
      key: const ValueKey<String>('quick-panel'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(appStrings.signingQuickYou, style: _sectionTitleStyle()),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey<String>('quick-name'),
          controller: name,
          onChanged: (_) => onNameChanged(),
          decoration: InputDecoration(labelText: appStrings.signingQuickYourName, helperText: appStrings.signingQuickNameHint, helperMaxLines: 2, isDense: true),
        ),
        const SizedBox(height: 14),
        for (final kind in SavedKind.values) _QuickPictureRow(kind: kind, picture: pictures[kind], onTap: busy ? null : () => onPicture(kind)),
        const SizedBox(height: 10),
        Text(appStrings.signingFields, style: _sectionTitleStyle()),
        const SizedBox(height: 6),
        _DetectStatus(state: state, onDetect: onDetect),
        const SizedBox(height: 8),
        Text(appStrings.signingQuickHint, style: hint),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: state,
          builder: (context, _) => _Palette(state: state, types: quickSignTypes, label: label, columns: 3, closeOnPlace: closeOnPlace),
        ),
        const SizedBox(height: 18),
        Text(appStrings.signingQuickSavedTo(signedName), style: hint),
        const SizedBox(height: 6),
        Text(appStrings.signingQuickConsent, style: hint),
      ],
    );
  }
}

/// Above the pages while a box is selected: what goes into it, filled in
/// right here (text typed, a tick, the picture changed), and remove.
class _QuickSelectionBar extends StatefulWidget {
  const _QuickSelectionBar({
    super.key,
    required this.field,
    required this.text,
    required this.ticked,
    required this.picture,
    required this.dateText,
    required this.onText,
    required this.onTick,
    required this.onPicture,
    required this.onDelete,
    required this.onDone,
  });

  final SigningField field;
  final String text;
  final bool ticked;
  final QuickSignPicture? picture;
  final String dateText;
  final ValueChanged<String> onText;
  final VoidCallback onTick;
  final VoidCallback onPicture;
  final VoidCallback onDelete;
  final VoidCallback onDone;

  @override
  State<_QuickSelectionBar> createState() => _QuickSelectionBarState();
}

class _QuickSelectionBarState extends State<_QuickSelectionBar> {
  final FocusNode _textFocus = FocusNode(debugLabel: 'quick-box-text');

  @override
  void initState() {
    super.initState();
    // The pages hold the focus after the tap that selected the box, so an
    // empty text box takes it explicitly: typing goes straight in.
    if (widget.field.type == FieldType.text && widget.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _textFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _textFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = FieldTypes.of(widget.field.type);
    final title = widget.field.name.isNotEmpty ? widget.field.name : _QuickSignPanel.label(widget.field.type);
    final Widget editor = switch (widget.field.type) {
      FieldType.text => TextFormField(
        key: const ValueKey<String>('quick-box-text'),
        initialValue: widget.text,
        focusNode: _textFocus,
        onChanged: widget.onText,
        onFieldSubmitted: (_) => widget.onDone(),
        decoration: InputDecoration(hintText: appStrings.signingQuickTypeHere, isDense: true),
      ),
      FieldType.checkbox => Align(
        alignment: Alignment.centerLeft,
        child: FilterChip(key: const ValueKey<String>('quick-box-tick'), label: Text(appStrings.signingQuickTicked), selected: widget.ticked, onSelected: (_) => widget.onTick()),
      ),
      FieldType.date => Text(widget.dateText, style: TextStyle(color: _textPrimary)),
      _ => Row(
        children: <Widget>[
          if (widget.picture != null) Flexible(child: _PaperTile(height: 36, child: _pictureImage(widget.picture!.png))),
          const SizedBox(width: 8),
          TextButton(key: const ValueKey<String>('quick-box-picture'), onPressed: widget.onPicture, child: Text(widget.picture == null ? appStrings.signingQuickAdd : appStrings.signingQuickChange)),
        ],
      ),
    };
    return Material(
      color: _bgCard,
      elevation: 6,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: _border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
        child: Row(
          children: <Widget>[
            Icon(spec.icon, size: 18, color: _textMuted),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width < 500 ? 80 : 160),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: editor),
            IconButton(key: const ValueKey<String>('quick-delete'), tooltip: appStrings.signingDeleteField, onPressed: widget.onDelete, icon: const Icon(Icons.delete_outline_rounded)),
            IconButton(tooltip: appStrings.done, onPressed: widget.onDone, icon: const Icon(Icons.check_rounded)),
          ],
        ),
      ),
    );
  }
}

/// Under the pages: how many boxes are still empty and a way to the next
/// one; on phones also the way to the details sheet.
class _QuickProgressBar extends StatelessWidget {
  const _QuickProgressBar({required this.empty, required this.total, required this.phone, required this.onNext, this.onDetails});

  final int empty;
  final int total;
  final bool phone;
  final VoidCallback onNext;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final text = total == 0 ? appStrings.signingQuickHint : (empty == 0 ? appStrings.signingQuickAllFilled : appStrings.signingQuickEmpty(empty));
    return Material(
      color: _bgCard,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(phone ? 8 : 16, 6, 8, 6),
          child: Row(
            children: <Widget>[
              if (onDetails != null) ...<Widget>[
                OutlinedButton.icon(key: const ValueKey<String>('quick-details'), onPressed: onDetails, icon: const Icon(Icons.tune_rounded, size: 18), label: Text(appStrings.signingQuickYou)),
                const SizedBox(width: 10),
              ],
              Icon(empty == 0 && total > 0 ? Icons.check_circle_rounded : Icons.info_outline_rounded, size: 18, color: empty == 0 && total > 0 ? _success : _textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Tooltip(
                  message: empty > 0 ? appStrings.signingQuickEmptyHint : '',
                  child: Text(
                    text,
                    key: const ValueKey<String>('quick-progress'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _textSecondary, fontSize: 12.5),
                  ),
                ),
              ),
              if (empty > 0)
                TextButton.icon(key: const ValueKey<String>('quick-next'), onPressed: onNext, icon: const Icon(Icons.arrow_downward_rounded, size: 16), label: Text(appStrings.signingQuickNext)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Your signature" / "Your initials": the picture in use and where it is
/// kept, with Add or Change.
class _QuickPictureRow extends StatelessWidget {
  const _QuickPictureRow({required this.kind, required this.picture, required this.onTap});

  final SavedKind kind;
  final QuickSignPicture? picture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final picture = this.picture;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          _PaperTile(height: 44, child: picture == null ? const SizedBox(width: 72) : _pictureImage(picture.png)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  kind == SavedKind.initials ? appStrings.signingQuickYourInitials : appStrings.signingQuickYourSignature,
                  style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                if (picture != null) Text(picture.isSaved ? appStrings.signingQuickFromProfile : appStrings.signingQuickOnlyNow, style: TextStyle(color: _textMuted, fontSize: 12)),
              ],
            ),
          ),
          TextButton(key: ValueKey<String>('quick-picture-${kind.name}'), onPressed: onTap, child: Text(picture == null ? appStrings.signingQuickAdd : appStrings.signingQuickChange)),
        ],
      ),
    );
  }
}

class _SavedPicture extends StatelessWidget {
  const _SavedPicture({required this.bytes});

  final Future<Uint8List> bytes;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(future: bytes, builder: (context, snapshot) => snapshot.hasData ? _pictureImage(snapshot.data!) : const SizedBox(width: 72));
}

/// A small signature picture; one that cannot be decoded leaves a blank.
Widget _pictureImage(Uint8List png) => Image.memory(png, width: 72, fit: BoxFit.contain, errorBuilder: (context, error, stack) => const SizedBox(width: 72));
