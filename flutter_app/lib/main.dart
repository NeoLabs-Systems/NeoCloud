import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerScaleEvent, PointerScrollEvent, PointerSignalEvent, TapGestureRecognizer;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:neolabs_flutter/neolabs_flutter.dart'
    show
        NeoAccountApi,
        NeoBootSplash,
        NeoAccountDataGroup,
        NeoAccountDataTexts,
        NeoAuthCard,
        NeoAuthHeading,
        NeoAuthPage,
        NeoAuthQrPlate,
        NeoCredentialField,
        NeoConfirmIdentityDialog,
        NeoCredentialFields,
        NeoFestiveController,
        NeoFestiveOverlay,
        NeoFestiveSettingsRow,
        NeoFestiveSurface,
        NeoForgotPasswordDialog,
        NeoHomeBanner,
        paletteOf,
        parseNeoFestiveEnabled,
        NeoIdentity,
        NeoLabeledField,
        NeoOrDivider,
        NeoQrSignInCard,
        NeoSensitiveBlur,
        NeoSettingsBlock,
        NeoSettingsCard,
        NeoSettingsChoice,
        NeoSettingsGroup,
        NeoSettingsHeading,
        NeoSettingsLayout,
        NeoSettingsListTile,
        NeoSettingsNav,
        NeoSettingsNavItem,
        NeoSettingsNavSection,
        NeoSettingsPageHeader,
        NeoSettingsPageView,
        NeoSettingsSaveStatus,
        NeoSettingsScopePill,
        NeoSettingsSignOutRow,
        NeoSettingsTag,
        NeoSessionsController,
        NeoSessionsGroup,
        NeoSessionsTexts,
        NeoSettingsRow,
        NeoSidebarButton,
        NeoUpdateApi,
        NeoUpdateBanner,
        NeoUpdateController,
        NeoUpdateSettings,
        NeoUpdateStrings,
        neoAuthInputDecoration,
        neoAuthLinkStyle;
import 'package:neocloud_background/neocloud_background.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import 'src/ai/ai_review.dart';
import 'src/ai/model_roles.dart';
import 'src/ai/neorouter_connect.dart';
import 'src/api/backend_client.dart';
import 'src/api/models.dart';
import 'src/assistant/cloud_assistant.dart';
import 'src/auth/qr_login_flow.dart';
import 'src/backend_url.dart';
import 'src/device/device_session.dart';
import 'src/device/local_wipe.dart';
import 'src/device/password_login.dart';
import 'src/files/batch.dart';
import 'src/convert/conversion_models.dart';
import 'src/files/file_format.dart';
import 'src/files/folder_pager.dart';
import 'src/files/file_saver.dart';
import 'src/files/folder_views.dart';
import 'src/files/selection_model.dart';
import 'src/files/undo.dart';
import 'src/files/unload_guard.dart';
import 'src/files/upload_journal.dart';
import 'src/handoff/background/handoff_background.dart';
import 'src/handoff/background/handoff_background_platform.dart';
import 'src/handoff/browser_notice.dart';
import 'src/handoff/handoff_controller.dart';
import 'src/handoff/handoff_models.dart';
import 'src/intake/incoming_actions.dart';
import 'src/files/upload_queue.dart';
import 'src/imports/import_progress.dart';
import 'src/l10n/app_language.dart';
import 'src/l10n/widget_localizations.dart';
import 'src/live/file_change_feed.dart';
import 'src/live/live_connection.dart';
import 'src/live/live_socket.dart';
import 'src/live/socket_io_frame.dart';
import 'src/mobile/background_reliability.dart';
import 'src/mobile/camera_upload.dart';
import 'src/mobile/qr_scanner.dart';
import 'src/mobile/share_intake.dart';
import 'src/navigation/app_route.dart';
import 'src/notes/note_frontmatter.dart';
import 'src/notes/note_markdown.dart';
import 'src/notes/note_models.dart';
import 'src/notes/note_session.dart';
import 'src/notes/note_store.dart';
import 'src/office/editor_frame.dart';
import 'src/office/office_editing.dart';
import 'src/pairing/pairing_link.dart';
import 'src/photos/gallery_launch.dart';
import 'src/photos/photo_layout.dart';
import 'src/photos/photo_library.dart';
import 'src/photos/photo_models.dart';
import 'src/photos/photo_thumbnails.dart';
import 'src/photos/photo_timeline.dart';
import 'src/signing/public_signing_http.dart';
import 'src/signing/signing.dart';
import 'src/pairing/scanned_code.dart';
import 'src/search/snippet.dart';
import 'src/security/password_strength.dart';
import 'src/security/bip39_words.dart';
import 'src/security/passphrase_strength.dart';
import 'src/security/recovery_words.dart';
import 'src/security/webauthn_client.dart';
import 'src/sharing/share_draft.dart';
import 'src/sharing/share_text.dart';
import 'src/theme/palette.dart';
import 'src/vault/vault_conversion.dart';
import 'src/vault/vault_sessions.dart';
import 'src/vault/vault_keys.dart';
import 'src/web/browser_location.dart';

part 'main_activity.dart';
part 'main_activity_feed.dart';
part 'main_admin.dart';
part 'main_admin_ai.dart';
part 'main_admin_ai_models.dart';
part 'main_admin_ai_user.dart';
part 'main_admin_backups.dart';
part 'main_admin_email.dart';
part 'main_admin_office.dart';
part 'main_admin_safety.dart';
part 'main_admin_search.dart';
part 'main_admin_update.dart';
part 'main_adaptive_sheet.dart';
part 'main_ai_byok.dart';
part 'main_ai_cleanup.dart';
part 'main_ai_duplicates.dart';
part 'main_ai_file_types.dart';
part 'main_ai_model_picker.dart';
part 'main_ai_neorouter.dart';
part 'main_ai_organize.dart';
part 'main_ai_review.dart';
part 'main_ai_rules.dart';
part 'main_ai_suggestion.dart';
part 'main_ai_summary.dart';
part 'main_ai_settings.dart';
part 'main_auth.dart';
part 'main_auth_email.dart';
part 'main_background_permissions.dart';
part 'main_camera_upload.dart';
part 'main_comments.dart';
part 'main_camera_status.dart';
part 'main_cloud_storage.dart';
part 'main_cloud_storage_browser.dart';
part 'main_cloud_storage_form.dart';
part 'main_cloud_storage_settings.dart';
part 'main_cloud_storage_strip.dart';
part 'main_command_palette.dart';
part 'main_connect.dart';
part 'main_connect_qr.dart';
part 'main_controller.dart';
part 'main_convert.dart';
part 'main_device_approval.dart';
part 'main_editor.dart';
part 'main_files.dart';
part 'main_files_actions.dart';
part 'main_files_dialogs.dart';
part 'main_files_items.dart';
part 'main_files_keyboard.dart';
part 'main_files_menu.dart';
part 'main_files_pages.dart';
part 'main_files_placeholders.dart';
part 'main_files_search.dart';
part 'main_files_search_hits.dart';
part 'main_files_view.dart';
part 'main_files_widgets.dart';
part 'main_handoff.dart';
part 'main_handoff_background.dart';
part 'main_handoff_incoming.dart';
part 'main_handoff_settings.dart';
part 'main_native_runtime.dart';
part 'main_office_editor.dart';
part 'main_import.dart';
part 'main_incoming.dart';
part 'main_incoming_drop.dart';
part 'main_import_jobs.dart';
part 'main_navigation.dart';
part 'main_node_details.dart';
part 'main_notes.dart';
part 'main_notes_ai.dart';
part 'main_notes_editor.dart';
part 'main_notes_widgets.dart';
part 'main_pair_landing.dart';
part 'main_pairing_dialog.dart';
part 'main_qr_login.dart';
part 'main_router.dart';
part 'main_password_strength.dart';
part 'main_photos.dart';
part 'main_photos_grid.dart';
part 'main_photos_local.dart';
part 'main_photos_viewer.dart';
part 'main_settings.dart';
part 'main_settings_account_data.dart';
part 'main_local_wipe.dart';
part 'main_request_files.dart';
part 'main_settings_devices.dart';
part 'main_settings_devices_wipe.dart';
part 'main_settings_email.dart';
part 'main_settings_pages.dart';
part 'main_settings_passkeys.dart';
part 'main_settings_webdav.dart';
part 'main_share_links.dart';
part 'main_share_form.dart';
part 'main_share_people.dart';
part 'main_signing_claim.dart';
part 'main_signing_delivery.dart';
part 'main_signing_editor.dart';
part 'main_signing_editor_pages.dart';
part 'main_signing_inspector.dart';
part 'main_signing_inbox.dart';
part 'main_signing_list.dart';
part 'main_signing_public.dart';
part 'main_signing_public_fields.dart';
part 'main_signing_public_states.dart';
part 'main_signing_quick.dart';
part 'main_signing_profile.dart';
part 'main_signing_send.dart';
part 'main_signing_status.dart';
part 'main_signing_status_parts.dart';
part 'main_signing_widgets.dart';
part 'main_shared.dart';
part 'main_shared_links_page.dart';
part 'main_shared_with_me.dart';
part 'main_mobile_shell.dart';
part 'main_shell.dart';
part 'main_spacing.dart';
part 'main_storage.dart';
part 'main_theme.dart';
part 'main_undo.dart';
part 'main_upload_panel.dart';
part 'main_vault.dart';
part 'main_vault_convert.dart';
part 'main_vault_recovery.dart';
part 'main_vault_unlock.dart';
part 'main_vault_widgets.dart';
part 'main_viewer.dart';

/// Where the API lives. Empty: the same origin that served the web app
/// (production, under /app). Set for development, e.g.
/// --dart-define=NEOCLOUD_BACKEND_URL=http://localhost:3344
const String _configuredBackendUrl = String.fromEnvironment('NEOCLOUD_BACKEND_URL');

Future<void> main() async {
  // Use the app root without a hash in the browser; a no-op off the web.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // Geist ships in assets/fonts/geist; the signing page must not call out.
  GoogleFonts.config.allowRuntimeFetching = false;
  await ensureAppLanguageLoaded();
  final preferences = await SharedPreferences.getInstance();
  final controller = NeoCloudController(
    client: BackendClient(baseUrl: _configuredBackendUrl),
    preferences: preferences,
    launchUri: kIsWeb ? Uri.base : null,
  );
  runApp(NeoCloudApp(controller: controller));
  unawaited(controller.boot());
}

/// Lets code outside the widget tree (files shared from other apps) show
/// dialogs.
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

class NeoCloudApp extends StatefulWidget {
  const NeoCloudApp({super.key, required this.controller});

  final NeoCloudController controller;

  @override
  State<NeoCloudApp> createState() => _NeoCloudAppState();
}

class _NeoCloudAppState extends State<NeoCloudApp> with WidgetsBindingObserver {
  late final _AppRouterDelegate _routerDelegate = _AppRouterDelegate(widget.controller);
  late final _AppRouteProvider _routeProvider = _AppRouteProvider();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // With the theme on "system" the colour tokens are read in build(), so a
  // change of the system appearance must rebuild every screen, not only the
  // ones that depend on Theme.of.
  @override
  void didChangePlatformBrightness() {
    if (_appThemeMode == ThemeMode.system) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _routerDelegate.dispose();
    _routeProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        _appThemeMode = controller.themeMode;
        return MaterialApp.router(
          key: ValueKey<String>('${_appBrightness.name}-${currentAppLanguage.code}'),
          title: 'NeoCloud',
          debugShowCheckedModeBanner: false,
          themeMode: controller.themeMode,
          theme: neoCloudTheme(Brightness.light),
          darkTheme: neoCloudTheme(Brightness.dark),
          locale: currentAppLanguage.locale,
          supportedLocales: AppLanguage.values.map((language) => language.locale),
          localizationsDelegates: appLocalizationsDelegates,
          routerDelegate: _routerDelegate,
          routeInformationParser: const _AppRouteParser(),
          routeInformationProvider: _routeProvider,
          // Signed-in visitors of the landing page are sent here; offer the way back.
          builder: (context, child) => NeoFestiveOverlay(
            controller: controller.festive,
            child: NeoHomeBanner(
              ready: !controller.isBooting && controller.isAuthenticated,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}

/// Picks the screen from the controller's state, like NeoAgent's root.
class NeoCloudRoot extends StatelessWidget {
  const NeoCloudRoot({super.key, required this.controller});

  final NeoCloudController controller;

  @override
  Widget build(BuildContext context) {
    final signing = controller.signingFlow;
    if (signing != null) return SigningPublicPage(controller: controller, flow: signing);
    if (controller.isBooting) return const SplashView();
    if (controller.pendingPairCode != null && !controller.usesDeviceLogin) return PairLandingView(controller: controller);
    if (!controller.isAuthenticated) {
      if (!controller.usesDeviceLogin) return AuthView(controller: controller);
      // A phone: the server, then the sign-in card for it; the browser
      // sign-in it offers continues on the connect screen.
      if (controller.passwordLogin != null && controller.pendingLogin == null) return AuthView(controller: controller);
      return ConnectView(controller: controller);
    }
    if (controller.pendingDeviceCode != null) return DeviceApprovalView(controller: controller);
    return HomeView(controller: controller);
  }
}
