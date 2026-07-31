import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/country_codes.dart';
import '../data/models/message.dart';
import '../data/models/phone_number.dart';
import '../data/repositories/number_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/send_service.dart';
import '../widgets/chat_bubble_preview.dart';
import '../widgets/format_toolbar.dart';
import '../widgets/number_picker_field.dart';

/// Create or edit a message, choose a number, and send.
///
/// The body editor is the focal element: it takes the available height and
/// holds focus on open. The title sits above it as a small, borderless label
/// with a sensible default already filled in, so it is there when wanted but
/// never demands attention.
class MessageEditorPage extends StatefulWidget {
  const MessageEditorPage({super.key, this.message, this.prefillNumber});

  final Message? message;
  final PhoneNumber? prefillNumber;

  @override
  State<MessageEditorPage> createState() => _MessageEditorPageState();
}

class _MessageEditorPageState extends State<MessageEditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final TextEditingController _phoneController;

  String _dialCode = defaultDialCode;
  List<PhoneNumber> _recentNumbers = [];

  /// True until the user edits the title themselves. While it holds, the title
  /// tracks the first line of the body so a default is never left stranded on
  /// a message it does not describe.
  bool _titleIsAuto = true;

  /// The last title this page wrote automatically. Anything else in the field
  /// must have come from the user.
  String _lastAutoTitle = '';

  bool _sending = false;
  String? _phoneError;

  bool get _isEditing => widget.message != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.message?.title ?? '');
    _bodyController = TextEditingController(text: widget.message?.body ?? '');
    _phoneController = TextEditingController(
      text: widget.prefillNumber?.nationalNumber ?? '',
    );

    // An existing message already has a title the user is responsible for.
    _titleIsAuto = !_isEditing;

    if (widget.prefillNumber != null) {
      _dialCode = widget.prefillNumber!.countryCode;
    }

    _titleController.addListener(_onTitleChanged);
    _bodyController.addListener(_onBodyChanged);
    _phoneController.addListener(_onPhoneChanged);
    _loadRecents();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The default label is localised and date-formatted, so it needs a context
    // — it cannot be built in initState.
    if (_titleIsAuto && _titleController.text.isEmpty) {
      _setAutoTitle(_defaultTitle());
    }
  }

  /// Writes an automatic title, remembering it so [_onTitleChanged] can tell
  /// our own writes apart from the user's typing.
  void _setAutoTitle(String value) {
    _lastAutoTitle = value;
    _titleController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  String _defaultTitle() {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppL10n.of(
      context,
    ).editorDefaultLabel(DateFormat.yMMMd(locale).format(DateTime.now()));
  }

  Future<void> _loadRecents() async {
    final numbers = await numberRepo.all();
    if (!mounted) return;
    setState(() {
      _recentNumbers = numbers.take(8).map((e) => e.number).toList();
    });
  }

  void _onTitleChanged() {
    if (!_titleIsAuto) return;
    // Anything in the field that we did not put there is the user typing, and
    // from then on the title is theirs.
    if (_titleController.text != _lastAutoTitle) _titleIsAuto = false;
  }

  void _onPhoneChanged() {
    setState(() {}); // Refresh the send button's enabled state.
  }

  void _onBodyChanged() {
    setState(() {}); // Refresh the preview and the send button's enabled state.
    if (!_titleIsAuto) return;

    final auto = _autoTitleFromBody();
    final next = auto.isNotEmpty ? auto : _defaultTitle();
    if (_titleController.text != next) _setAutoTitle(next);
  }

  /// First line of the body, trimmed to something label-sized.
  String _autoTitleFromBody() {
    final firstLine = _bodyController.text.split('\n').first.trim();
    if (firstLine.isEmpty) return '';
    return firstLine.length <= 40
        ? firstLine
        : '${firstLine.substring(0, 40).trimRight()}…';
  }

  String _resolvedTitle() {
    final typed = _titleController.text.trim();
    if (typed.isNotEmpty) return typed;
    final auto = _autoTitleFromBody();
    return auto.isNotEmpty ? auto : _defaultTitle();
  }

  Future<void> _send() async {
    final l10n = AppL10n.of(context);
    setState(() {
      _sending = true;
      _phoneError = null;
    });

    final result = await sendService.send(
      title: _resolvedTitle(),
      body: _bodyController.text,
      countryCode: _dialCode,
      rawNational: _phoneController.text,
      existingMessageId: widget.message?.id,
    );

    if (!mounted) return;
    setState(() => _sending = false);

    switch (result.outcome) {
      case SendOutcome.launched:
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.sendOpenedInWhatsapp)));

      case SendOutcome.invalidNumber:
        setState(() => _phoneError = l10n.sendInvalidNumber);

      case SendOutcome.emptyBody:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.sendEmptyBody)));

      case SendOutcome.whatsappMissing:
      case SendOutcome.failed:
        // The message is already saved at this point, so the dialog can be
        // purely about recovering the handoff.
        await _showWhatsAppMissingDialog(result.body ?? _bodyController.text);
        if (mounted) Navigator.of(context).pop(true);
    }
  }

  Future<void> _showWhatsAppMissingDialog(String body) async {
    final l10n = AppL10n.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sendNoWhatsappTitle),
        content: Text(l10n.sendNoWhatsappBody),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: body));
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.sendCopied)));
            },
            child: Text(l10n.sendCopyMessage),
          ),
          TextButton(
            onPressed: () {
              launchUrl(
                Uri.parse(
                  'https://play.google.com/store/apps/details?id=com.whatsapp',
                ),
                mode: LaunchMode.externalApplication,
              );
              Navigator.pop(ctx);
            },
            child: Text(l10n.sendGetWhatsapp),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final theme = Theme.of(context);
    final canSend =
        !_sending &&
        _bodyController.text.trim().isNotEmpty &&
        _phoneController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editorTitleEdit : l10n.editorTitleNew),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Deliberately unadorned: no filled box, no floating label, so
              // it reads as a caption rather than the first form field.
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: l10n.editorLabelHint,
                  prefixIcon: const Icon(Icons.label_outline_rounded, size: 16),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ),
              const Divider(height: 20),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _bodyController,
                        autofocus: !_isEditing,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        minLines: 5,
                        maxLines: 12,
                        style: theme.textTheme.bodyLarge,
                        // Adds Bold / Italic / Strikethrough / Monospace
                        // alongside the platform's Cut / Copy / Paste.
                        contextMenuBuilder: buildFormatContextMenu,
                        decoration: InputDecoration(
                          hintText: l10n.editorBodyHint,
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.editorSelectFormatHint,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 20),

                      Text(
                        l10n.editorPreview,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ChatBubblePreview(
                        text: _bodyController.text,
                        placeholder: l10n.editorPreviewEmpty,
                      ),
                      const SizedBox(height: 24),

                      NumberPickerField(
                        dialCode: _dialCode,
                        controller: _phoneController,
                        recents: _recentNumbers,
                        errorText: _phoneError,
                        onDialCodeChanged: (code) =>
                            setState(() => _dialCode = code),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: canSend ? _send : null,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(l10n.editorSend),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
