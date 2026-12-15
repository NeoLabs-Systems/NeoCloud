import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:neolabs_flutter/neolabs_flutter.dart';

import '../api/backend_client.dart';
import '../l10n/app_language.dart';

/// The assistant's API (internal/assistant) for the shared agent session.
/// [language] asks for the tools' labels in the app's language.
class _AssistantTransport implements NeoAgentTransport {
  _AssistantTransport(this.api, this.language);

  final AiApi api;
  final String language;

  @override
  Future<Map<String, dynamic>> view() => api.assistantView(language);

  @override
  Future<Map<String, dynamic>> events(int after) => api.assistantEvents(after, language);

  @override
  Future<void> send(String text) => api.assistantSend(text);

  @override
  Future<void> decide(String approvalId, {required bool approve}) => api.assistantDecide(approvalId, approve: approve);

  @override
  Future<void> reset() => api.assistantReset();

  @override
  Future<void> stop() => api.assistantStop();
}

/// The shared NeoLabs assistant over [child]: a launcher in the corner that
/// opens a chat answering through the account's own AI model.
///
/// It shows only while [available] (the server's check that AI is on, the
/// person opted in, the assistant switch is on and a model can use tools);
/// otherwise [child] shows alone, kept in place so pages keep their state
/// when it comes and goes.
class CloudAssistant extends StatefulWidget {
  const CloudAssistant({
    super.key,
    required this.api,
    required this.userId,
    required this.available,
    required this.onOpen,
    required this.child,
  });

  final AiApi api;

  /// The signed-in account; a new account starts a new session.
  final int? userId;
  final bool available;

  /// Opens a link element's target: an app section by name, or
  /// `signing:<id>` for one signing document. Returns false for a target the
  /// app does not know.
  final bool Function(String section) onOpen;
  final Widget child;

  @override
  State<CloudAssistant> createState() => _CloudAssistantState();
}

class _CloudAssistantState extends State<CloudAssistant> {
  final GlobalKey _childKey = GlobalKey();
  NeoAgentSession? _session;
  String? _sessionFor;

  @override
  void dispose() {
    _session?.dispose();
    super.dispose();
  }

  /// The session of the signed-in person in the app's language (a new
  /// language reloads the chat with its labels).
  NeoAgentSession _sessionOf(NeoAssistantStrings strings, String language) {
    final who = '${widget.userId}/$language';
    if (_session == null || _sessionFor != who) {
      _session?.dispose();
      _sessionFor = who;
      _session = NeoAgentSession(
        transport: _AssistantTransport(widget.api, language),
        strings: strings,
        onLink: _open,
        icons: _icons,
      )..load();
    }
    return _session!..strings = strings;
  }

  void _open(String target) {
    if (!widget.onOpen(target)) return;
    // On a phone the sheet covers the page it just opened.
    if (MediaQuery.sizeOf(context).width < NeoBreakpoints.mobile) _session?.controller.hide();
  }

  /// The NeoLabs mascot, the assistant's face in NeoRouter too.
  static final NeoAssistantAvatarBuilder _avatar = neoMascotAvatar(product: 'NeoCloud');

  static const Map<String, IconData> _icons = <String, IconData>{
    'search_help': Icons.menu_book_outlined,
    'list_folder': Icons.folder_outlined,
    'search_files': Icons.search_rounded,
    'file_info': Icons.description_outlined,
    'storage_overview': Icons.pie_chart_outline_rounded,
    'create_folder': Icons.create_new_folder_outlined,
    'rename': Icons.drive_file_rename_outline_rounded,
    'move': Icons.drive_file_move_outline,
    'move_to_trash': Icons.delete_outline_rounded,
    'list_links': Icons.link_rounded,
    'create_link': Icons.add_link_rounded,
    'turn_off_link': Icons.link_off_rounded,
    'review_status': Icons.auto_awesome_outlined,
    'organize_folder': Icons.auto_awesome_outlined,
    'suggest_for_files': Icons.auto_awesome_outlined,
    'list_suggestions': Icons.fact_check_outlined,
    'decide_suggestions': Icons.fact_check_outlined,
    'accept_changed': Icons.sell_outlined,
    'cleanup_overview': Icons.cleaning_services_outlined,
    'remove_empty_folders': Icons.folder_delete_outlined,
    'list_people': Icons.group_outlined,
    'invite_person': Icons.person_add_alt_outlined,
    'stop_sharing_with': Icons.person_remove_outlined,
    'list_signing': Icons.draw_outlined,
    'prepare_signing': Icons.draw_outlined,
    'send_for_signing': Icons.send_outlined,
  };

  NeoAssistantStrings _strings(AppL10n t, String tag) {
    final now = DateTime.now();
    return NeoAssistantStrings(
      title: t.assistTitle,
      subtitle: t.assistSubtitle,
      eyebrow: '${DateFormat.EEEE(tag).format(now)} · ${DateFormat.MMMd(tag).format(now)}',
      greeting: now.hour < 12
          ? t.assistMorning
          : now.hour < 18
          ? t.assistAfternoon
          : t.assistEvening,
      intro: t.assistIntro,
      placeholder: t.assistPlaceholder,
      statusLine: t.assistStatus,
      sendHint: t.assistSendHint,
      launcherTooltip: t.assistOpen,
      closeLabel: t.close,
      newChat: t.assistNewChat,
      thinking: t.assistThinking,
      stepsCount: t.assistSteps,
      waitingForOk: t.assistWaiting,
      allowOnce: t.assistAllow,
      notNow: t.assistNotNow,
      copy: t.copy,
      copied: t.assistCopied,
      failed: t.assistFailed,
      messageLabel: t.assistMessage,
      sendLabel: t.assistSend,
      shownOnce: t.assistShownOnce,
      stepDone: t.assistStepDone,
      stepRunning: t.assistStepRunning,
      stepFailed: t.assistStepFailed,
      stepNeedsOk: t.assistStepNeedsOk,
      approved: t.assistApproved,
      declined: t.assistDeclined,
      stopped: t.assistStopped,
      limitReached: t.assistLimit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    if (!widget.available || widget.userId == null) {
      // Signed out or switched off: the next showing starts afresh.
      if (_session != null) {
        _session!.dispose();
        _session = null;
        _sessionFor = null;
      }
      return child;
    }
    final t = appStrings;
    final language = currentAppLanguage.locale.languageCode;
    final strings = _strings(t, currentAppLanguage.locale.toLanguageTag());
    final session = _sessionOf(strings, language);
    return NeoAssistantHost(
      controller: session.controller,
      strings: strings,
      onLink: _open,
      avatarBuilder: _avatar,
      textBuilder: (context, text) => _BoldText(text),
      starters: <NeoAssistantStarter>[
        NeoAssistantStarter(icon: Icons.pie_chart_outline_rounded, title: t.assistStartSpace, caption: t.assistStartSpaceHint),
        NeoAssistantStarter(icon: Icons.search_rounded, title: t.assistStartFind, caption: t.assistStartFindHint),
        NeoAssistantStarter(icon: Icons.add_link_rounded, title: t.assistStartShare, caption: t.assistStartShareHint),
        NeoAssistantStarter(icon: Icons.auto_awesome_outlined, title: t.assistStartTidy, caption: t.assistStartTidyHint),
      ],
      child: child,
    );
  }
}

/// An answer as plain text, with **bold** spans (the one formatting the
/// assistant is told it may use).
class _BoldText extends StatelessWidget {
  const _BoldText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.copyWith(fontSize: 14.5, height: 1.55);
    final parts = text.split('**');
    return SelectableText.rich(
      TextSpan(
        style: style,
        children: <TextSpan>[
          for (var i = 0; i < parts.length; i++)
            TextSpan(text: parts[i], style: i.isOdd && i < parts.length - 1 ? const TextStyle(fontWeight: FontWeight.w600) : null),
        ],
      ),
    );
  }
}
