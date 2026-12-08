part of 'main.dart';

/// Converts [nodes] to another format: the person picks the format, the
/// server converts in the background and the new files land next to the
/// originals (shared files: in the account's own top folder).
Future<void> showConvertDialog(BuildContext context, NeoCloudController controller, List<FileNode> nodes) async {
  final files = nodes.where((node) => !node.isFolder && !node.inVault).toList();
  if (files.isEmpty) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final choice = await showAdaptiveSheet<_ConvertChoice>(
    context: context,
    builder: (_) => _ConvertDialog(controller: controller, files: files),
  );
  if (choice == null) return;
  await _runConversions(controller, messenger, choice);
}

/// Which files go to which format.
class _ConvertChoice {
  const _ConvertChoice(this.files, this.target);

  final List<FileNode> files;
  final ConvertTarget target;
}

/// Starts the jobs and follows them with one snackbar until they finish.
Future<void> _runConversions(NeoCloudController controller, ScaffoldMessengerState? messenger, _ConvertChoice choice) async {
  final format = choice.target.format.shortName;
  final List<ConversionJob> started;
  try {
    started = await controller.client.startConversions(choice.files.map((file) => file.id).toList(), choice.target.format.id);
  } catch (error) {
    messenger?.showSnackBar(SnackBar(content: Text(controller.friendlyError(error))));
    return;
  }
  if (started.isEmpty) return;
  final jobs = <String, ConversionJob>{for (final job in started) job.id: job};
  var cancelled = false;
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      duration: const Duration(days: 1),
      content: Row(
        children: <Widget>[
          const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              started.length == 1 ? appStrings.convertRunning(started.single.sourceName, format) : appStrings.convertRunningMany(started.length, format),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      action: SnackBarAction(
        label: appStrings.cancel,
        onPressed: () {
          cancelled = true;
          for (final job in jobs.values.where((job) => !job.state.finished)) {
            unawaited(controller.client.cancelConversion(job.id).catchError((Object _) {}));
          }
        },
      ),
    ),
  );

  // Quick at first (most conversions take seconds), then calmer.
  final began = DateTime.now();
  var failedPolls = 0;
  while (jobs.values.any((job) => !job.state.finished) && !cancelled) {
    final waited = DateTime.now().difference(began);
    if (waited > const Duration(hours: 2)) break;
    await Future<void>.delayed(waited < const Duration(seconds: 20) ? const Duration(milliseconds: 700) : const Duration(seconds: 3));
    for (final job in jobs.values.where((job) => !job.state.finished).toList()) {
      try {
        jobs[job.id] = await controller.client.conversionJob(job.id);
        failedPolls = 0;
      } catch (_) {
        // A brief disconnect: keep following; give up after a long one.
        if (++failedPolls > 40) {
          jobs[job.id] = ConversionJob(id: job.id, state: ConversionState.failed, sourceId: job.sourceId, sourceName: job.sourceName, target: job.target);
        }
      }
    }
  }

  messenger?.hideCurrentSnackBar();
  final done = jobs.values.where((job) => job.state == ConversionState.done).toList();
  final failed = jobs.values.where((job) => job.state == ConversionState.failed).toList();
  if (done.isNotEmpty) controller.notifyFilesChanged();
  if (cancelled && done.isEmpty) {
    messenger?.showSnackBar(SnackBar(content: Text(appStrings.convertCancelled)));
    return;
  }
  if (done.isEmpty) {
    final reason = failed.length == 1 ? failed.single.error : null;
    messenger?.showSnackBar(SnackBar(content: Text(reason ?? appStrings.convertFailed), duration: const Duration(seconds: 8)));
    return;
  }
  final String message;
  if (failed.isNotEmpty) {
    message = '${appStrings.convertPartly(done.length, failed.length)} ${failed.first.error ?? ''}'.trim();
  } else if (done.length == 1) {
    message = appStrings.convertDone(done.single.resultName ?? done.single.sourceName);
  } else {
    message = appStrings.convertDoneMany(done.length, format);
  }
  messenger?.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 8),
      action: SnackBarAction(label: done.length == 1 ? appStrings.open : appStrings.convertShow, onPressed: () => unawaited(_openConverted(controller, messenger, done))),
    ),
  );
}

/// Opens one result in the viewer, or the folder of several.
Future<void> _openConverted(NeoCloudController controller, ScaffoldMessengerState? messenger, List<ConversionJob> done) async {
  final first = done.first;
  if (done.length > 1 || first.resultId == null) {
    controller.openFolder(first.resultParentId == 'root' ? null : first.resultParentId);
    return;
  }
  try {
    final node = await controller.client.getNode(first.resultId!);
    final context = messenger?.context;
    if (context == null || !context.mounted) return;
    await showFileViewer(context, controller, <FileNode>[node], 0);
  } catch (error) {
    messenger?.showSnackBar(SnackBar(content: Text(controller.friendlyError(error))));
  }
}

class _ConvertDialog extends StatefulWidget {
  const _ConvertDialog({required this.controller, required this.files});

  final NeoCloudController controller;
  final List<FileNode> files;

  @override
  State<_ConvertDialog> createState() => _ConvertDialogState();
}

class _ConvertDialogState extends State<_ConvertDialog> {
  List<FileNode> _usable = const <FileNode>[];
  List<FileConversions> _reach = const <FileConversions>[];
  List<ConvertTarget> _targets = const <ConvertTarget>[];
  ConvertFormat? _from;
  int _skipped = 0;
  bool _loading = true;
  String? _error;
  ConvertTarget? _selected;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final found = await Future.wait(widget.files.map((file) => widget.controller.client.conversionsFor(file.id)));
      final usable = <FileNode>[];
      final reach = <FileConversions>[];
      for (var i = 0; i < found.length; i++) {
        if (found[i].usable) {
          usable.add(widget.files[i]);
          reach.add(found[i]);
        }
      }
      final formats = reach.map((file) => file.from!.id).toSet();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _usable = usable;
        _reach = reach;
        _skipped = widget.files.length - usable.length;
        _from = formats.length == 1 ? reach.first.from : null;
        _targets = FileConversions.common(reach);
        _selected = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = widget.controller.friendlyError(error);
      });
    }
  }

  String _familyLabel(FormatFamily family) => switch (family) {
    FormatFamily.document => appStrings.convertFamilyDocuments,
    FormatFamily.spreadsheet => appStrings.convertFamilySpreadsheets,
    FormatFamily.presentation => appStrings.convertFamilyPresentations,
    FormatFamily.image => appStrings.convertFamilyImages,
    FormatFamily.audio => appStrings.convertFamilyAudio,
    FormatFamily.video => appStrings.convertFamilyVideo,
  };

  /// The files to convert to [target]: those already in that format stay.
  _ConvertChoice _choice(ConvertTarget target) => _ConvertChoice(<FileNode>[
    for (var i = 0; i < _usable.length; i++)
      if (_reach[i].needsConverting(target.format.id)) _usable[i],
  ], target);

  /// What the person should know before converting to [target].
  String _hint(ConvertTarget target) {
    if (target.archive) return appStrings.convertHintArchive;
    return switch (target.fidelity) {
      ConversionFidelity.text => appStrings.convertHintText,
      ConversionFidelity.layout => appStrings.convertHintLayout,
      ConversionFidelity.exact => appStrings.convertHintExact,
    };
  }

  Widget _header() {
    final single = widget.files.length == 1 ? widget.files.single : null;
    return Row(
      children: <Widget>[
        if (single != null) _FileIcon(node: single, size: 30) else Icon(Icons.library_add_check_outlined, size: 26, color: _textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                single?.name ?? appStrings.selectedCount(widget.files.length),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600),
              ),
              if (_from != null && single == null) Text(_from!.shortName, style: TextStyle(color: _textMuted, fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _body() {
    if (_loading) return const _LoadingPlaceholder();
    if (_error != null) return _LoadError(message: _error!, onRetry: () => unawaited(_load()));
    if (_targets.isEmpty) {
      return _InlineNote(message: _usable.length > 1 ? appStrings.convertNoneCommon : appStrings.convertNone);
    }
    final byFamily = <FormatFamily, List<ConvertTarget>>{};
    for (final target in _targets) {
      byFamily.putIfAbsent(target.format.family, () => <ConvertTarget>[]).add(target);
    }
    // The source's own kind first: a Word file most often becomes another document.
    final families = FormatFamily.values.where(byFamily.containsKey).toList()..sort((a, b) => (a == _from?.family ? 0 : 1).compareTo(b == _from?.family ? 0 : 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_skipped > 0) ...<Widget>[_InlineNote(message: appStrings.convertSkipped(_skipped)), const SizedBox(height: 14)],
        for (final family in families) ...<Widget>[
          Text(_familyLabel(family).toUpperCase(), style: _sectionEyebrowStyle()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final target in byFamily[family]!)
                _FormatTile(target: target, selected: _selected?.format == target.format, onTap: () => setState(() => _selected = target), onConfirm: () => Navigator.of(context).pop(_choice(target))),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return _AdaptiveDialog(
      title: Row(
        children: <Widget>[
          Icon(Icons.transform_rounded, size: 20, color: _accent),
          const SizedBox(width: 10),
          Expanded(child: Text(appStrings.convertTitle)),
        ],
      ),
      content: SizedBox(
        width: 560,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.62),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _header(),
                const SizedBox(height: 16),
                _body(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: selected == null
                      ? const SizedBox.shrink()
                      : KeyedSubtree(
                          key: ValueKey<String>(selected.format.id),
                          child: _InlineNote(
                            message: _hint(selected),
                            icon: selected.fidelity == ConversionFidelity.exact && !selected.archive ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
                            color: selected.fidelity == ConversionFidelity.text ? _warning : null,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(appStrings.cancel)),
        FilledButton.icon(
          onPressed: selected == null ? null : () => Navigator.of(context).pop(_choice(selected)),
          icon: const Icon(Icons.transform_rounded, size: 18),
          label: Text(selected == null ? appStrings.convertTitle : appStrings.convertStart(selected.format.shortName)),
        ),
      ],
    );
  }
}

/// One format to pick: the short name people know it by (the full name as
/// a tooltip), and a mark when the result keeps less than the original.
class _FormatTile extends StatelessWidget {
  const _FormatTile({required this.target, required this.selected, required this.onTap, required this.onConfirm});

  final ConvertTarget target;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final format = target.format;
    final String? badge = target.archive
        ? appStrings.convertBadgeArchive
        : target.fidelity == ConversionFidelity.text
        ? appStrings.convertBadgeText
        : null;
    return Tooltip(
      message: format.label,
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        button: true,
        selected: selected,
        label: '${format.label}${badge == null ? '' : ', $badge'}',
        excludeSemantics: true,
        child: Material(
          color: selected ? _accentMuted : _bgSecondary,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: onTap,
            onDoubleTap: onConfirm,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 104,
              padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(color: selected ? _accent : _border, width: selected ? 1.5 : 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          format.shortName,
                          style: TextStyle(color: selected ? _accent : _textPrimary, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.3),
                        ),
                      ),
                      if (selected) Icon(Icons.check_circle_rounded, size: 16, color: _accent),
                    ],
                  ),
                  if (badge != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: _warning.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        badge,
                        style: TextStyle(color: _textSecondary, fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
