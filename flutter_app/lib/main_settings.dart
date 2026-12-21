part of 'main.dart';

// Settings, laid out like NeoAgent's: a 268px page rail beside the open page
// on wide screens, the page list then the page on phones. The rail, page
// header and the group / row / choice building blocks are NeoAgent's.

enum SettingsScope { account, preferences }

enum SettingsPage {
  profile,
  signingProfile,
  security,
  devices,
  sharedLinks,
  storage,
  imports,
  cloudStorage,
  ai,
  general,
  cameraUpload,
}

extension SettingsScopeInfo on SettingsScope {
  String get label => this == SettingsScope.account
      ? appStrings.settingsScopeAccount
      : appStrings.settingsScopeApp;
}

extension SettingsPageInfo on SettingsPage {
  SettingsScope get scope =>
      this == SettingsPage.general || this == SettingsPage.cameraUpload
      ? SettingsScope.preferences
      : SettingsScope.account;

  /// Camera upload is available only on supported devices.
  bool visibleFor(NeoCloudController controller) {
    switch (this) {
      case SettingsPage.profile:
      case SettingsPage.signingProfile:
      case SettingsPage.security:
      case SettingsPage.devices:
      case SettingsPage.imports:
      case SettingsPage.cloudStorage:
      case SettingsPage.ai:
        return true;
      case SettingsPage.cameraUpload:
        return controller.cameraUploads.supported;
      case SettingsPage.sharedLinks:
      case SettingsPage.storage:
      case SettingsPage.general:
        return true;
    }
  }

  String get label {
    switch (this) {
      case SettingsPage.profile:
        return appStrings.pageProfile;
      case SettingsPage.signingProfile:
        return appStrings.signingProfilePage;
      case SettingsPage.security:
        return appStrings.pageSecurity;
      case SettingsPage.devices:
        return appStrings.pageDevices;
      case SettingsPage.sharedLinks:
        return appStrings.pageSharedLinks;
      case SettingsPage.storage:
        return appStrings.pageStorage;
      case SettingsPage.imports:
        return appStrings.pageImport;
      case SettingsPage.cloudStorage:
        return appStrings.pageCloudStorage;
      case SettingsPage.ai:
        return appStrings.aiPage;
      case SettingsPage.general:
        return appStrings.pageGeneral;
      case SettingsPage.cameraUpload:
        return appStrings.pageCameraUpload;
    }
  }

  String get description {
    switch (this) {
      case SettingsPage.profile:
        return appStrings.pageProfileDescription;
      case SettingsPage.signingProfile:
        return appStrings.signingProfilePageDescription;
      case SettingsPage.security:
        return appStrings.pageSecurityDescription;
      case SettingsPage.devices:
        return appStrings.pageDevicesDescription;
      case SettingsPage.sharedLinks:
        return appStrings.pageSharedLinksDescription;
      case SettingsPage.storage:
        return appStrings.pageStorageDescription;
      case SettingsPage.imports:
        return appStrings.pageImportDescription;
      case SettingsPage.cloudStorage:
        return appStrings.pageCloudStorageDescription;
      case SettingsPage.ai:
        return appStrings.aiPageDescription;
      case SettingsPage.general:
        return appStrings.pageGeneralDescription;
      case SettingsPage.cameraUpload:
        return appStrings.pageCameraUploadDescription;
    }
  }

  IconData get icon {
    switch (this) {
      case SettingsPage.profile:
        return Icons.person_outline_rounded;
      case SettingsPage.signingProfile:
        return Icons.draw_outlined;
      case SettingsPage.security:
        return Icons.lock_outline_rounded;
      case SettingsPage.devices:
        return Icons.devices_outlined;
      case SettingsPage.sharedLinks:
        return Icons.link_rounded;
      case SettingsPage.storage:
        return Icons.cloud_outlined;
      case SettingsPage.imports:
        return Icons.move_to_inbox_outlined;
      case SettingsPage.cloudStorage:
        return Icons.cloud_sync_outlined;
      case SettingsPage.ai:
        return Icons.auto_awesome_outlined;
      case SettingsPage.general:
        return Icons.tune_rounded;
      case SettingsPage.cameraUpload:
        return Icons.photo_camera_outlined;
    }
  }
}

/// The phone signs out by forgetting its token, after asking: connecting
/// again means signing in once more.
Future<void> _confirmDisconnect(
  BuildContext context,
  NeoCloudController controller,
) => _confirmDelete(
  context,
  title: appStrings.disconnectTitle,
  message: appStrings.disconnectMessage(controller.connectedServer),
  confirmLabel: appStrings.disconnect,
  onConfirm: controller.logout,
);

class SettingsPanel extends StatefulWidget {
  const SettingsPanel({super.key, required this.controller});

  final NeoCloudController controller;

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  /// Filters the page list, as in NeoRouter and NeoAgent.
  final TextEditingController _search = TextEditingController();

  NeoCloudController get controller => widget.controller;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _nav({required SettingsPage? selected, required bool compact}) =>
      _SettingsNav(
        controller: controller,
        search: _search,
        onSearch: () => setState(() {}),
        selected: selected,
        compact: compact,
        onOpened: () => setState(_search.clear),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final visible = SettingsPage.values
            .where((page) => page.visibleFor(controller))
            .toList();
        final selected = controller.settingsPage;
        final page = visible.contains(selected) ? selected : null;
        final compact = constraints.maxWidth < 760;
        final shown = page ?? visible.first;
        final showNavigation = compact && page == null;
        final layout = NeoSettingsLayout(
          navigation: _nav(
            selected: showNavigation ? null : shown,
            compact: compact,
          ),
          content: _SettingsPageView(
            key: ValueKey<SettingsPage>(shown),
            controller: controller,
            page: shown,
            onBack: compact && page != null
                ? () => controller.setSettingsPage(null)
                : null,
          ),
          showNavigationOnCompact: showNavigation,
          railColor: _bgSecondary,
          borderColor: _border,
          breakpoint: 760,
          railWidth: 268,
        );
        if (!compact || page == null) return layout;
        // On a phone a page sits on top of the list: back returns to it.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.setSettingsPage(null);
          },
          child: layout,
        );
      },
    );
  }
}

/// The page list: a rail beside the open page on wide screens, the whole
/// screen on a phone.
class _SettingsNav extends StatelessWidget {
  const _SettingsNav({
    required this.controller,
    required this.search,
    required this.onSearch,
    required this.selected,
    required this.compact,
    required this.onOpened,
  });

  final NeoCloudController controller;
  final TextEditingController search;
  final VoidCallback onSearch;
  final SettingsPage? selected;
  final bool compact;

  /// Called after a page opens, to clear the search.
  final VoidCallback onOpened;

  bool _matches(SettingsPage page) {
    final query = search.text.trim().toLowerCase();
    return query.isEmpty ||
        '${page.label} ${page.description}'.toLowerCase().contains(query);
  }

  void _openPage(SettingsPage page) {
    controller.setSettingsPage(page);
    onOpened();
  }

  @override
  Widget build(BuildContext context) {
    final pages = SettingsPage.values
        .where((page) => page.visibleFor(controller) && _matches(page))
        .toList();
    final sections = <NeoSettingsNavSection>[
      for (final scope in SettingsScope.values)
        NeoSettingsNavSection(
          label: scope.label,
          items: <NeoSettingsNavItem>[
            for (final page in pages.where((page) => page.scope == scope))
              NeoSettingsNavItem(
                id: page.name,
                label: page.label,
                icon: page.icon,
              ),
          ],
        ),
    ];
    final Widget? footer = !controller.usesDeviceLogin
        ? null
        : compact
        ? _SettingsCardList(
            children: <Widget>[
              _SettingsListTile(
                icon: Icons.logout_rounded,
                title: appStrings.disconnect,
                onTap: () => unawaited(_confirmDisconnect(context, controller)),
              ),
            ],
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OutlinedButton.icon(
              onPressed: () =>
                  unawaited(_confirmDisconnect(context, controller)),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(appStrings.disconnect),
            ),
          );
    return NeoSettingsNav(
      palette: _palette,
      title: appStrings.settingsTitle,
      sections: sections,
      selectedId: selected?.name,
      compact: compact,
      onSelect: (id) {
        final page = SettingsPage.values.where((p) => p.name == id).firstOrNull;
        if (page != null) _openPage(page);
      },
      searchController: search,
      searchHint: appStrings.settingsSearchHint,
      onSearchChanged: (_) => onSearch(),
      emptyLabel: appStrings.paletteNothing,
      compactLeading: qrScannerSupported && controller.usesDeviceLogin
          ? _ScanQrTile(controller: controller)
          : null,
      footer: footer,
    );
  }
}

class _SettingsPageView extends StatelessWidget {
  const _SettingsPageView({
    super.key,
    required this.controller,
    required this.page,
    this.onBack,
  });

  final NeoCloudController controller;
  final SettingsPage page;

  /// Set on a phone, where the page covers the list.
  final VoidCallback? onBack;

  bool _cameraTabRoot(BuildContext context) =>
      controller.selectedSection == AppSection.settings &&
      page == SettingsPage.cameraUpload &&
      MediaQuery.sizeOf(context).width < AppBreakpoints.mobile;

  @override
  Widget build(BuildContext context) => NeoSettingsPageView(
    onBack: onBack != null && !_cameraTabRoot(context) ? onBack : null,
    backLabel: appStrings.settingsTitle,
    header: _SettingsPageHeader(controller: controller, page: page),
    child: _settingsPageBody(controller, page),
  );
}

Widget _settingsPageBody(NeoCloudController controller, SettingsPage page) {
  switch (page) {
    case SettingsPage.profile:
      return _ProfileSettingsPage(controller: controller);
    case SettingsPage.signingProfile:
      return _SigningProfileSettingsPage(controller: controller);
    case SettingsPage.security:
      return _SecuritySettingsPage(controller: controller);
    case SettingsPage.devices:
      return _DevicesSettingsPage(controller: controller);
    case SettingsPage.sharedLinks:
      return _SharedLinksSettingsPage(controller: controller);
    case SettingsPage.storage:
      return _StorageSettingsPage(controller: controller);
    case SettingsPage.imports:
      return _ImportSettingsPage(controller: controller);
    case SettingsPage.cloudStorage:
      return _CloudStorageSettingsPage(controller: controller);
    case SettingsPage.ai:
      return AiSettingsPage(controller: controller);
    case SettingsPage.general:
      return _GeneralSettingsPage(controller: controller);
    case SettingsPage.cameraUpload:
      return _CameraUploadSettingsPage(controller: controller);
  }
}

/// Scope, title and description of a page, plus whether changes are saved.
class _SettingsPageHeader extends StatelessWidget {
  const _SettingsPageHeader({required this.controller, required this.page});

  final NeoCloudController controller;
  final SettingsPage page;

  bool get _showSaveStatus =>
      page.scope == SettingsScope.preferences ||
      controller.isSavingSettings ||
      controller.settingsSaveError != null;

  @override
  Widget build(BuildContext context) {
    final local = page == SettingsPage.cameraUpload;
    final saving = controller.isSavingSettings;
    final failed = controller.settingsSaveError != null;
    final statusLabel = saving
        ? appStrings.saving
        : failed
        ? appStrings.settingsSaveFailed
        : appStrings.settingsSaveHint;
    return NeoSettingsPageHeader(
      palette: _palette,
      eyebrow: page.scope.label,
      title: page.label,
      description: page.description,
      trailing: NeoSettingsScopePill(
        palette: _palette,
        icon: local ? Icons.devices_outlined : Icons.cloud_outlined,
        label: local
            ? appStrings.settingsDeviceHint
            : appStrings.settingsAccountHint,
      ),
      status: _showSaveStatus
          ? NeoSettingsSaveStatus(
              palette: _palette,
              label: statusLabel,
              saving: saving,
              failed: failed,
            )
          : null,
    );
  }
}

class _SettingsScopePill extends StatelessWidget {
  const _SettingsScopePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) =>
      NeoSettingsScopePill(palette: _palette, icon: icon, label: label);
}

/// A titled block of settings: a heading and optional help line, then its
/// rows on one surface, separated by hairlines.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.children,
    this.description,
    this.trailing,
  });

  final String title;
  final String? description;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => NeoSettingsGroup(
    palette: _palette,
    title: title,
    description: description,
    trailing: trailing,
    children: children,
  );
}

/// The heading over a group of settings, also used over content that brings
/// its own layout, like the messaging channel grid.
class _SettingsHeading extends StatelessWidget {
  const _SettingsHeading({
    required this.title,
    this.description,
    this.trailing,
  });

  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => NeoSettingsHeading(
    palette: _palette,
    title: title,
    description: description,
    trailing: trailing,
  );
}

/// Rows on a single card, split by hairlines.
class _SettingsCardList extends StatelessWidget {
  const _SettingsCardList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      NeoSettingsCard(palette: _palette, children: children);
}

/// One setting: label and help on the left, its control on the right. On a
/// narrow screen the control moves under the label.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.label,
    this.description,
    this.control,
    this.fillControl = false,
    this.tag,
    this.blurDescription = false,
    this.blurControl = false,
  });

  final String label;
  final String? description;
  final Widget? control;

  /// Gives the control a fixed width beside the label and the full width
  /// under it. Pickers and text fields need this; switches and buttons size
  /// themselves.
  final bool fillControl;

  /// Short qualifier next to the label, such as "This device".
  final String? tag;

  final bool blurDescription;
  final bool blurControl;

  @override
  Widget build(BuildContext context) => NeoSettingsRow(
    palette: _palette,
    label: label,
    description: description,
    control: control,
    fillControl: fillControl,
    tag: tag,
    blurDescription: blurDescription,
    blurControl: blurControl,
  );
}

/// Free-form content inside a group, for forms and lists.
class _SettingsBlock extends StatelessWidget {
  const _SettingsBlock({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => NeoSettingsBlock(child: child);
}

/// Small neutral tag next to a label (NeoRouter's MetaPill).
class _SettingsTag extends StatelessWidget {
  const _SettingsTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) =>
      NeoSettingsTag(palette: _palette, label: label);
}

/// A row that opens something, for the page list on a phone.
class _SettingsListTile extends StatelessWidget {
  const _SettingsListTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NeoSettingsListTile(
    palette: _palette,
    icon: icon,
    title: title,
    onTap: onTap,
  );
}

/// A one-of-a-few choice; the theme gives it NeoRouter's look.
class _SettingsChoice<T extends Object> extends StatelessWidget {
  const _SettingsChoice({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) => NeoSettingsChoice<T>(
    value: value,
    options: options,
    onChanged: onChanged,
  );
}
