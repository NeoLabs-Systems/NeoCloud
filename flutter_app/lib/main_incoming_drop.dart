part of 'main.dart';

// After a drop: the files are already uploading into the folder; a small bar
// at the foot of the page shows how far they are and offers the other quick
// actions (sign yourself, send to device, share a link). It never blocks the
// page, goes away by itself a while after the uploads finish (not while the
// pointer rests on it), and × closes it at once.

/// One drop: what was dropped and where it is uploading.
class _DropRound {
  const _DropRound({required this.files, required this.folderId, required this.folderName, required this.inVault});

  final List<UploadSource> files;
  final String folderId;
  final String folderName;
  final bool inVault;
}

class _DropActionsBar extends StatefulWidget {
  const _DropActionsBar({super.key, required this.controller, required this.round, required this.onClose});

  final NeoCloudController controller;
  final _DropRound round;
  final VoidCallback onClose;

  @override
  State<_DropActionsBar> createState() => _DropActionsBarState();
}

class _DropActionsBarState extends State<_DropActionsBar> {
  static const Duration _linger = Duration(seconds: 10);

  Timer? _hide;
  bool _hovering = false;
  bool _busy = false;

  UploadQueue get _uploads => widget.controller.uploads;

  @override
  void initState() {
    super.initState();
    _uploads.addListener(_onProgress);
    _onProgress();
  }

  @override
  void dispose() {
    _uploads.removeListener(_onProgress);
    _hide?.cancel();
    super.dispose();
  }

  List<UploadTask> get _tasks => <UploadTask>[
    for (final source in widget.round.files) ..._uploads.tasks.where((task) => identical(task.source, source)).take(1),
  ];

  bool get _finished => _tasks.every((task) => task.finished);

  void _onProgress() {
    if (!mounted) return;
    setState(() {});
    _scheduleHide();
  }

  void _scheduleHide() {
    if (!_finished || _hovering || _busy) {
      _hide?.cancel();
      _hide = null;
      return;
    }
    _hide ??= Timer(_linger, widget.onClose);
  }

  Future<void> _run(IncomingAction action) async {
    setState(() => _busy = true);
    _scheduleHide();
    try {
      await _runIncomingAction(context, widget.controller, action, widget.round.files, folderId: widget.round.folderId);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onClose();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    final tasks = _tasks;
    final done = tasks.where((task) => task.status == UploadStatus.done).length;
    final failed = tasks.where((task) => task.status == UploadStatus.failed).length;
    final sent = tasks.fold<int>(0, (sum, task) => sum + task.sentBytes);
    final total = tasks.fold<int>(0, (sum, task) => sum + task.source.size);
    final finished = _finished;
    final count = round.files.length;
    final what = count == 1 ? round.files.single.name : appStrings.incomingFileCount(count);
    final status = !finished
        ? appStrings.incomingUploadingTo(round.folderName)
        : failed > 0
        ? appStrings.incomingSomeFailed(failed)
        : appStrings.incomingUploadedTo(round.folderName);
    final actions = incomingActions(round.files, origin: IncomingOrigin.drop, inVault: round.inVault);
    final phone = MediaQuery.sizeOf(context).width < AppBreakpoints.mobile;
    return MouseRegion(
      onEnter: (_) {
        _hovering = true;
        _scheduleHide();
      },
      onExit: (_) {
        _hovering = false;
        _scheduleHide();
      },
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: _bgCard,
          elevation: 6,
          shadowColor: Colors.black38,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.panel), side: BorderSide(color: _borderLight)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 6,
                    children: <Widget>[
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: phone ? 260 : 300),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              failed > 0 ? Icons.error_outline_rounded : (finished ? Icons.check_circle_outline_rounded : Icons.cloud_upload_outlined),
                              size: 20,
                              color: failed > 0 ? _danger : (finished ? _success : _accent),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(what, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600, fontSize: 13.5)),
                                  Text(
                                    finished || count == 1 ? status : '$status · $done/$count',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: _textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final action in actions)
                            phone
                                ? IconButton(tooltip: action.label, onPressed: _busy ? null : () => unawaited(_run(action)), icon: Icon(action.icon, size: 20, color: _textSecondary))
                                : TextButton.icon(
                                    onPressed: _busy ? null : () => unawaited(_run(action)),
                                    icon: Icon(action.icon, size: 17),
                                    label: Text(action.label),
                                    style: TextButton.styleFrom(foregroundColor: _textPrimary, visualDensity: VisualDensity.compact),
                                  ),
                          IconButton(tooltip: appStrings.close, onPressed: widget.onClose, icon: Icon(Icons.close_rounded, size: 18, color: _textMuted)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!finished) LinearProgressIndicator(minHeight: 2, value: total <= 0 ? null : (sent / total).clamp(0.0, 1.0), backgroundColor: Colors.transparent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
