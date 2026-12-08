part of 'main.dart';

/// "a.txt, b.txt and 3 more" for messages about several items.
String _itemNames(List<FileNode> nodes) {
  const shown = 3;
  final names = nodes.take(shown).map((node) => '“${node.name}”').join(', ');
  return nodes.length > shown ? appStrings.filesAndMore(names, nodes.length - shown) : names;
}

/// What can be done to items. Everything reversible applies at once, shows
/// in the listing before the server answers, and offers Undo; what fails is
/// put back and named, with Retry.
mixin _FilesActions on _FilesBase {
  UploadCipher? get _uploadCipher {
    final vault = vaultId;
    return vault == null ? null : controller.vaults.cipherFor(vault);
  }

  /// A name as the server should store it: encrypted inside a vault.
  Future<String> storedName(String name, {String? vault}) async {
    final target = vault ?? vaultId;
    return target == null ? name : controller.vaults.encryptName(target, name);
  }

  void _announceUndo(String message, {Future<void> Function()? onUndo}) {
    controller.undo.show(UndoEntry(message: message, onUndo: onUndo));
  }

  void _failed(String Function(String names) message, List<BatchFailure<FileNode>> failures, VoidCallback retry) {
    if (!mounted) return;
    final nodes = failures.map((failure) => failure.item).toList();
    final reason = controller.friendlyError(failures.first.error);
    setError(_FilesError('${message(_itemNames(nodes))} $reason', retry: retry));
  }

  // Uploads

  Future<void> pickAndUpload() async {
    if (!canWrite) return;
    final result = await FilePicker.platform.pickFiles(allowMultiple: true, withReadStream: true);
    if (result == null) return;
    final sources = <UploadSource>[
      for (final file in result.files)
        if (file.readStream != null) UploadSource(name: file.name, size: file.size, openRead: () => file.readStream!),
    ];
    controller.uploads.enqueue(currentFolderId, sources, cipher: _uploadCipher);
  }

  /// Dropped files and whole folder trees; folders are recreated on the
  /// server as their files arrive.
  Future<void> uploadDropped(List<DropItem> dropped) async {
    final sources = <UploadSource>[];
    Future<void> collect(DropItem item, String folder) async {
      if (item is DropItemDirectory) {
        final path = folder.isEmpty ? item.name : '$folder/${item.name}';
        for (final child in item.children) {
          await collect(child, path);
        }
        return;
      }
      sources.add(UploadSource(
        name: item.name,
        size: await item.length(),
        openRead: item.openRead,
        folder: folder,
        modifiedAt: await item.lastModified(),
      ));
    }

    if (vaultLocked || !canWrite) return;
    for (final item in dropped) {
      await collect(item, '');
    }
    if (sources.isEmpty) return;
    // Uploading is what a drop means; the bar offers the other quick actions.
    controller.uploads.enqueue(currentFolderId, sources, cipher: _uploadCipher);
    if (mounted) {
      setState(() => dropRound = _DropRound(files: sources, folderId: currentFolderId, folderName: folderName, inVault: vaultId != null));
    }
  }

  // Creating

  Future<void> newFolder() async {
    if (!canWrite) return;
    final name = await _promptText(context, title: appStrings.newFolder, label: appStrings.folderName, confirmLabel: appStrings.create);
    if (name == null) return;
    await guard(() async {
      await controller.client.createFolder(currentFolderId, await storedName(name));
      await load(quiet: true);
    });
  }

  Future<void> newVault() async {
    if (inShare) return;
    final folder = await showNewVaultDialog(context, controller, parentId: currentFolderId);
    if (folder != null) controller.openFolder(folder.id);
  }

  /// Turns [node] into a vault in its place, or continues doing so.
  Future<void> convertToVault(FileNode node) async {
    final vault = await showConvertToVault(context, controller, node);
    if (!mounted) return;
    if (vault != null) {
      controller.openFolder(vault.id);
    } else {
      await load(quiet: true);
    }
  }

  // Opening

  void open(FileNode node) {
    if (node.isFolder) {
      if (searching) clearSearch();
      goToFolder(node.id);
      return;
    }
    final files = visibleItems.where((n) => !n.isFolder).toList();
    unawaited(showFileViewer(
      context,
      controller,
      files,
      files.indexWhere((n) => n.id == node.id),
      readOnly: !canWrite,
      aiAllowed: aiAllowedFor,
    ));
  }

  /// Converts the files of [nodes] to another format (folders and vault
  /// files are left out: the server can't read the latter).
  Future<void> convertFiles(List<FileNode> nodes) async {
    final files = nodes.where((node) => !node.isFolder && !node.inVault).toList();
    if (files.isEmpty) return;
    selection.clear();
    await showConvertDialog(context, controller, files);
  }

  void openContainingFolder(FileNode node) {
    clearSearch();
    controller.openFolder(node.parentId);
  }

  void download(List<FileNode> nodes) {
    unawaited(guard(() async {
      // Vault files are decrypted one by one; a ZIP would hold ciphertext.
      if (nodes.any((node) => node.inVault)) {
        for (final node in nodes.where((node) => !node.isFolder)) {
          await controller.downloadFile(node);
        }
        return;
      }
      if (nodes.length == 1 && !nodes.first.isFolder) {
        await controller.downloadFile(nodes.first);
        return;
      }
      await controller.downloadZip(nodes);
    }));
  }

  // Trash

  /// Moves [nodes] to the trash right away; Undo restores them.
  Future<void> trash(List<FileNode> nodes) async {
    if (nodes.isEmpty || !canWrite) return;
    final before = visibleItems;
    final ids = nodes.map((node) => node.id).toSet();
    selection.clear();
    updateItems((list) => list.where((node) => !ids.contains(node.id)).toList());
    final failures = await runBatch(nodes, (node) => controller.client.trashNode(node.id));
    _putBack(failures.map((failure) => failure.item).toList(), before);
    final done = nodes.where((node) => !failures.any((failure) => failure.item.id == node.id)).toList();
    if (done.isNotEmpty) {
      _announceUndo(appStrings.undoTrashed(done.length, done.first.name), onUndo: () => _restore(done));
      controller.notifyFilesChanged();
    }
    if (failures.isNotEmpty) {
      _failed(appStrings.filesTrashFailed, failures, () => unawaited(trash(failures.map((failure) => failure.item).toList())));
    }
  }

  Future<void> _restore(List<FileNode> nodes) async {
    final failures = await runBatch(nodes, (node) => controller.client.restoreFromTrash(node.id));
    controller.notifyFilesChanged();
    if (failures.isNotEmpty) _failed(appStrings.filesRestoreFailed, failures, () => unawaited(_restore(failures.map((f) => f.item).toList())));
  }

  /// Puts [failed] items back where they were in [before].
  void _putBack(List<FileNode> failed, List<FileNode> before) {
    if (failed.isEmpty || !mounted) return;
    final ids = failed.map((node) => node.id).toSet();
    updateItems((list) {
      final present = list.map((node) => node.id).toSet();
      final restored = <FileNode>[
        for (final node in before)
          if (present.contains(node.id) || ids.contains(node.id)) node,
      ];
      return restored.length >= list.length ? restored : list;
    });
  }

  // Moving

  /// Moves [nodes] into [targetId]; used by drag & drop, cut & paste and the
  /// folder picker. Undo moves each back where it came from.
  Future<void> moveTo(List<FileNode> nodes, String targetId, String targetName) async {
    final moving = nodes.where((node) => node.id != targetId && node.parentId != targetId).toList();
    if (moving.isEmpty || !canWrite) return;
    final before = visibleItems;
    final ids = moving.map((node) => node.id).toSet();
    selection.clear();
    // Leaving this folder: gone from the listing. In search results the item
    // stays, now in its new folder.
    updateItems((list) => searching
        ? <FileNode>[for (final node in list) ids.contains(node.id) ? node.copyWith(parentId: targetId) : node]
        : list.where((node) => !ids.contains(node.id)).toList());
    final failures = await runBatch(moving, (node) => controller.client.updateNode(node.id, parentId: targetId));
    _putBack(failures.map((failure) => failure.item).toList(), before);
    final done = moving.where((node) => !failures.any((failure) => failure.item.id == node.id)).toList();
    if (done.isNotEmpty) {
      _announceUndo(appStrings.undoMoved(done.length, targetName), onUndo: () => _moveBack(done));
      controller.notifyFilesChanged();
    }
    if (failures.isNotEmpty) {
      _failed(
        (names) => appStrings.filesMoveFailed(names, targetName),
        failures,
        () => unawaited(moveTo(failures.map((failure) => failure.item).toList(), targetId, targetName)),
      );
    }
  }

  Future<void> _moveBack(List<FileNode> nodes) async {
    final failures = await runBatch(nodes, (node) => controller.client.updateNode(node.id, parentId: node.parentId ?? 'root'));
    controller.notifyFilesChanged();
    if (failures.isNotEmpty) _failed(appStrings.filesUndoFailed, failures, () => unawaited(_moveBack(failures.map((f) => f.item).toList())));
  }

  Future<void> move(List<FileNode> nodes) async {
    if (inShare) return;
    final target = await showFolderPicker(context, controller, exclude: nodes.map((n) => n.id).toSet());
    if (target == null) return;
    await moveTo(nodes, target.$1, target.$2);
  }

  /// Ctrl/⌘+X: remembers what to move; Ctrl/⌘+V in another folder moves it.
  void cut(List<FileNode> nodes) {
    if (nodes.isEmpty || !canWrite) return;
    setState(() => _cutNodes = List<FileNode>.unmodifiable(nodes));
    _announceUndo(appStrings.filesCut(nodes.length));
  }

  Future<void> paste() async {
    final nodes = _cutNodes;
    if (nodes.isEmpty || searching || vaultLocked || !canWrite) return;
    setState(() => _cutNodes = const <FileNode>[]);
    await moveTo(nodes, currentFolderId, folderName);
  }

  // Renaming and copying

  Future<void> rename(FileNode node) async {
    if (!canWrite) return;
    holdLiveUpdates(renameHold, true);
    try {
      final name = await _promptText(
        context,
        title: appStrings.rename,
        label: appStrings.newName,
        confirmLabel: appStrings.rename,
        initialValue: node.name,
        selectStem: !node.isFolder,
      );
      if (name == null || name == node.name || !mounted) return;
      await renameTo(node, name);
    } finally {
      holdLiveUpdates(renameHold, false);
    }
  }

  Future<void> renameTo(FileNode node, String name) async {
    updateItems((list) => <FileNode>[for (final item in list) item.id == node.id ? item.copyWith(name: name) : item]);
    try {
      // The vault folder itself keeps a plain name; what's inside is encrypted.
      final encrypt = node.inVault && !await controller.vaults.isVaultRoot(node);
      await controller.client.updateNode(node.id, name: encrypt ? await storedName(name, vault: node.vaultId) : name);
      _announceUndo(appStrings.undoRenamed(name), onUndo: () => _renameBack(node, encrypt));
      controller.notifyFilesChanged();
    } catch (failure) {
      if (!mounted) return;
      updateItems((list) => <FileNode>[for (final item in list) item.id == node.id ? node : item]);
      setError(_FilesError(
        '${appStrings.filesRenameFailed(node.name)} ${controller.friendlyError(failure)}',
        retry: () => unawaited(renameTo(node, name)),
      ));
    }
  }

  Future<void> _renameBack(FileNode node, bool encrypted) async {
    await guard(() async {
      await controller.client.updateNode(node.id, name: encrypted ? (node.cipherName ?? await storedName(node.name, vault: node.vaultId)) : node.name);
      controller.notifyFilesChanged();
    });
  }

  Future<void> copy(FileNode node) => guard(() async {
    // The server's "name (1)" would garble an encrypted name.
    final inside = node.inVault && !await controller.vaults.isVaultRoot(node);
    final taken = visibleItems.map((item) => item.name).toSet();
    final copied = await controller.client.copyNode(
      node.id,
      name: inside ? await storedName(nextFreeName(node.name, taken, isFolder: node.isFolder), vault: node.vaultId) : null,
    );
    controller.notifyFilesChanged();
    _announceUndo(appStrings.copied2, onUndo: () => trashQuietly(copied));
  });

  /// A copy of a shared item in the account's own files (on its own quota).
  Future<void> saveToMyFiles(FileNode node) => guard(() async {
    final copied = await controller.client.copyNode(node.id, parentId: 'root');
    controller.notifyFilesChanged();
    _announceUndo(appStrings.sharedSavedToMyFiles(node.name), onUndo: () => trashQuietly(copied));
  });

  Future<void> trashQuietly(FileNode node) => guard(() async {
    await controller.client.trashNode(node.id);
    controller.notifyFilesChanged();
  });

  // Favorites

  /// Stars or unstars [nodes] (all get the state the first one doesn't have).
  Future<void> toggleFavorite(List<FileNode> nodes) async {
    if (inShare) return;
    if (nodes.isEmpty) return;
    final favorite = !nodes.first.favorite;
    final ids = nodes.map((node) => node.id).toSet();
    updateItems((list) => <FileNode>[for (final item in list) ids.contains(item.id) ? item.copyWith(favorite: favorite) : item]);
    final failures = await runBatch(nodes, (node) => controller.client.setFavorite(node.id, favorite));
    if (failures.isEmpty) {
      _announceUndo(favorite ? appStrings.filesStarred(nodes.length) : appStrings.filesUnstarred(nodes.length));
      return;
    }
    final failed = failures.map((failure) => failure.item.id).toSet();
    updateItems((list) => <FileNode>[for (final item in list) failed.contains(item.id) ? item.copyWith(favorite: !favorite) : item]);
    _failed(appStrings.filesFavoriteFailed, failures, () => unawaited(toggleFavorite(failures.map((f) => f.item).toList())));
  }

  // AI

  /// Excludes a folder of the account's own from AI, or includes it again.
  Future<void> setAiExcluded(FileNode folder, bool excluded) async {
    final messenger = ScaffoldMessenger.of(context);
    updateItems((list) => <FileNode>[for (final item in list) item.id == folder.id ? item.copyWith(aiExcluded: excluded) : item]);
    try {
      await controller.ai.setFolderExcluded(folder.id, excluded);
      controller.aiReview.noteFolders(<FileNode>[folder.copyWith(aiExcluded: excluded)]);
      messenger.showSnackBar(SnackBar(content: Text(excluded ? appStrings.aiFolderExcluded(folder.name) : appStrings.aiFolderIncluded(folder.name))));
    } catch (error) {
      updateItems((list) => <FileNode>[for (final item in list) item.id == folder.id ? item.copyWith(aiExcluded: !excluded) : item]);
      messenger.showSnackBar(SnackBar(content: Text(_aiFriendlyError(controller, error))));
    }
  }

  /// Asks AI for [kinds] (`names`, `folders`, `tags`) of suggestions for
  /// the files among [nodes]. They land in Review; for one file the
  /// suggestion opens here once it is ready.
  Future<void> requestAi(List<FileNode> nodes, List<String> kinds) async {
    final files = nodes.where((node) => !node.isFolder && aiAllowedFor(node)).toList();
    if (files.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    String batchId;
    try {
      batchId = await controller.ai.requestSuggestions(nodeIds: files.map((node) => node.id).toList(), kinds: kinds);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_aiFriendlyError(controller, error))));
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: Text(appStrings.aiRequested(files.length)),
      action: SnackBarAction(label: appStrings.aiReviewNav, onPressed: () => controller.setSelectedSection(AppSection.review)),
    ));
    final batch = await controller.aiReview.follow(batchId);
    if (!mounted || files.length != 1 || controller.selectedSection != AppSection.files) return;
    final node = files.single;
    if (controller.aiReview.pendingFor(node.id).isNotEmpty) {
      unawaited(showAiSuggestionsFor(context, controller, visibleItems.where((item) => item.id == node.id).firstOrNull ?? node));
    } else if (batch != null && batch.finished) {
      messenger.showSnackBar(SnackBar(content: Text(appStrings.aiNothingSuggested(node.name))));
    }
  }

  /// The AI entries of a file's or folder's menu: suggestions when AI may
  /// look at it, and for a folder of the account's own the switch that
  /// keeps AI out (shown while excluded too, to let it back in).
  List<_FileAction> aiActionsFor(FileNode node) {
    final settings = controller.settings;
    final allowed = aiAllowedFor(node);
    if (!node.isFolder) {
      if (!allowed) return const <_FileAction>[];
      return <_FileAction>[
        if (settings.aiFeatureOn('names'))
          _FileAction(Icons.auto_awesome_outlined, appStrings.aiSuggestName, () => unawaited(requestAi(subjectFor(node), const <String>['names']))),
        if (settings.aiFeatureOn('folders'))
          _FileAction(Icons.drive_file_move_outline, appStrings.aiSuggestFolder, () => unawaited(requestAi(subjectFor(node), const <String>['folders']))),
        if (settings.aiFeatureOn('summaries'))
          _FileAction(Icons.notes_rounded, appStrings.aiSummarize, () => unawaited(showAiSummarySheet(context, controller, node))),
      ];
    }
    final organize = allowed && <String>['names', 'folders', 'tags'].any(settings.aiFeatureOn);
    return <_FileAction>[
      if (organize) _FileAction(Icons.auto_awesome_outlined, appStrings.aiOrganizeFolder, () => unawaited(showAiOrganizeSheet(context, controller, node))),
      if (!inShare && !node.inVault)
        _FileAction(
          node.aiExcluded ? Icons.auto_awesome_outlined : Icons.do_not_disturb_on_outlined,
          node.aiExcluded ? appStrings.aiFolderInclude : appStrings.aiFolderExclude,
          () => unawaited(setAiExcluded(node, !node.aiExcluded)),
        ),
    ];
  }

  /// The selection bar's AI menu: suggestions for every selected file.
  List<_FileAction> aiSelectionActions(List<FileNode> nodes) {
    final files = nodes.where((node) => !node.isFolder && aiAllowedFor(node)).toList();
    if (files.isEmpty) return const <_FileAction>[];
    final settings = controller.settings;
    return <_FileAction>[
      if (settings.aiFeatureOn('names'))
        _FileAction(Icons.auto_awesome_outlined, appStrings.aiSuggestNames, () => unawaited(requestAi(files, const <String>['names']))),
      if (settings.aiFeatureOn('folders'))
        _FileAction(Icons.drive_file_move_outline, appStrings.aiSuggestFolders, () => unawaited(requestAi(files, const <String>['folders']))),
      if (settings.aiFeatureOn('tags'))
        _FileAction(Icons.sell_outlined, appStrings.aiSuggestTags, () => unawaited(requestAi(files, const <String>['tags']))),
    ];
  }

  /// Send copies of the files in [nodes] (not folders, not vault files) to another of the account's devices.
  Future<void> sendToDevice(List<FileNode> nodes) async {
    final sendable = <FileNode>[for (final node in nodes) if (!node.isFolder && !node.inVault) node];
    if (sendable.isEmpty) return;
    await showSendToDevice(context, controller, nodes: sendable);
  }

  // Menus

  /// What an action applies to: the selection if [node] is in it, else just [node].
  List<FileNode> subjectFor(FileNode node) {
    if (selection.isSelected(node.id)) return selectedNodes;
    return <FileNode>[node];
  }

  /// What can be done to [node]: the everyday actions first, the rest in
  /// groups (Share and send, Organize, Sign, AI, Details) that only show
  /// when they hold something, and Move to trash last. In a shared folder:
  /// no links, stars or versions (they stay the owner's), changes only with
  /// write access, and a copy into the account's own files instead of
  /// "Move to".
  List<_FileAction> actionsFor(FileNode node) {
    final vault = node.inVault;
    final own = !inShare;
    final file = !node.isFolder;
    final signable = own && file && !vault && signableKindOf(node.name, node.mime).isSignable;
    return <_FileAction>[
      _FileAction(file ? Icons.open_in_new_rounded : Icons.folder_open_outlined, appStrings.open, () => open(node), shortcut: '↵'),
      if (canWrite && !vault && controller.office.canEdit(node)) _FileAction(Icons.edit_outlined, appStrings.officeEdit, () => unawaited(showOfficeEditor(context, controller, node))),
      if (searching) _FileAction(Icons.drive_folder_upload_outlined, appStrings.searchOpenFolder, () => openContainingFolder(node), quick: true),
      if (!vault || file) _FileAction(Icons.download_rounded, file ? appStrings.download : appStrings.downloadZip, () => download(subjectFor(node)), quick: true),
      if (file && !vault && isConvertibleName(node.name)) _FileAction(Icons.transform_rounded, appStrings.convertAction, () => unawaited(convertFiles(subjectFor(node)))),
      if (canWrite) _FileAction(Icons.drive_file_rename_outline_rounded, appStrings.rename, () => unawaited(rename(node)), shortcut: 'F2'),
      if (!own) _FileAction(Icons.drive_file_move_rtl_outlined, appStrings.sharedSaveToMyFiles, () => unawaited(saveToMyFiles(node))),
      _FileAction.group(Icons.share_outlined, appStrings.filesMenuShare, <_FileAction>[
        if (own && !vault) _FileAction(Icons.share_outlined, appStrings.shareLink, () => unawaited(showShareLinkDialog(context, controller, node)), quick: true),
        if (own && !vault && file) _FileAction(Icons.send_to_mobile_rounded, appStrings.handoffTitle, () => unawaited(sendToDevice(subjectFor(node))), quick: true),
        if (own && !vault && !file) _FileAction(Icons.inbox_outlined, appStrings.requestFiles, () => unawaited(requestFilesInto(context, controller, node)), quick: true),
      ]),
      _FileAction.group(Icons.drive_file_move_outline, appStrings.filesMenuOrganize, <_FileAction>[
        if (own) _FileAction(Icons.drive_file_move_outline, appStrings.moveTo, () => unawaited(move(subjectFor(node)))),
        if (canWrite) _FileAction(Icons.content_cut_rounded, appStrings.filesCutAction, () => cut(subjectFor(node)), shortcut: _shortcutLabel('X')),
        if (canWrite) _FileAction(Icons.copy_rounded, appStrings.makeCopy, () => unawaited(copy(node))),
        if (own)
          _FileAction(
            node.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
            node.favorite ? appStrings.filesUnstar : appStrings.filesStar,
            () => unawaited(toggleFavorite(subjectFor(node))),
            quick: true,
          ),
        if (own && !file && !vault)
          _FileAction(
            Icons.enhanced_encryption_outlined,
            vaultConversionPending(controller, node.id) ? appStrings.vaultConvertResumeAction : appStrings.vaultConvertAction,
            () => unawaited(convertToVault(node)),
          ),
      ]),
      _FileAction.group(AppSection.signing.icon, appStrings.filesMenuSign, <_FileAction>[
        if (signable) _FileAction(AppSection.signing.icon, appStrings.signingPrepare, () => unawaited(startSigningFromFile(context, controller, node))),
        if (signable) _FileAction(Icons.draw_outlined, appStrings.signingQuickAction, () => unawaited(startQuickSign(context, controller, node))),
        if (own && file && node.signed)
          _FileAction(Icons.description_outlined, appStrings.signingDownloadWithoutCertificate, () => unawaited(guard(() => controller.downloadSignedWithoutCertificate(node)))),
      ]),
      _FileAction.group(Icons.auto_awesome_outlined, appStrings.aiMenu, aiActionsFor(node)),
      _FileAction.group(Icons.info_outline_rounded, appStrings.details, <_FileAction>[
        if (own && file && !vault) _FileAction(Icons.history_rounded, appStrings.versions, () => unawaited(showVersionsDialog(context, controller, node))),
        if (!vault) _FileAction(Icons.forum_outlined, appStrings.nodeDetailsAction, () => unawaited(showNodeDetails(context, controller, node))),
      ]),
      if (canWrite) _FileAction(Icons.delete_outline_rounded, appStrings.moveToTrash, () => unawaited(trash(subjectFor(node))), danger: true, quick: true, shortcut: 'Del'),
    ];
  }
}

/// "⌘X" on Apple platforms, "Ctrl+X" elsewhere.
String _shortcutLabel(String key) {
  final apple = defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.iOS;
  return apple ? '⌘$key' : 'Ctrl+$key';
}
