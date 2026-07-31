import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/contacts/contacts_service.dart';
import '../data/models/message.dart';
import '../data/models/phone_number.dart';
import '../data/repositories/message_repository.dart';
import '../data/repositories/number_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../routes.dart';
import '../widgets/formatted_text.dart';
import '../widgets/number_label_dialog.dart';
import '../widgets/skeleton_card.dart';

/// Everything ever sent to one number.
class NumberDetailPage extends StatefulWidget {
  const NumberDetailPage({super.key, required this.numberId});

  final int numberId;

  @override
  State<NumberDetailPage> createState() => _NumberDetailPageState();
}

class _NumberDetailPageState extends State<NumberDetailPage> {
  PhoneNumber? _number;
  List<SentMessage> _history = [];
  bool _loaded = false;

  /// Whether anything changed, so the Numbers tab knows to reload on pop.
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final number = await numberRepo.byId(widget.numberId);
    final history = await messageRepo.forNumber(widget.numberId);
    if (!mounted) return;
    setState(() {
      _number = number;
      _history = history;
      _loaded = true;
    });
  }

  Future<void> _editLabel() async {
    final number = _number;
    if (number == null) return;

    final result = await showNumberLabelDialog(context, number: number);
    if (result == null) return;

    await numberRepo.setLabel(
      number.id!,
      result.label,
      source: LabelSource.manual,
    );
    _dirty = true;
    await _load();
  }

  Future<void> _saveToContacts() async {
    final number = _number;
    if (number == null || !mounted) return;

    final l10n = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // A number with no label has no name to save under, so ask for one first.
    var displayName = number.label?.trim() ?? '';
    if (displayName.isEmpty) {
      final result = await showNumberLabelDialog(context, number: number);
      if (result?.label == null) return;
      displayName = result!.label!;
      await numberRepo.setLabel(
        number.id!,
        displayName,
        source: LabelSource.manual,
      );
    }

    final saved = await contactsService.saveToContacts(number, displayName);
    _dirty = true;
    await _load();

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved ? l10n.contactsSavedToContacts : l10n.contactsSaveFailed,
          ),
        ),
      );
  }

  Future<void> _composeToThisNumber() async {
    final number = _number;
    if (number == null) return;
    final sent = await AppRoutes.openEditor(context, prefillNumber: number);
    if (sent == true) {
      _dirty = true;
      await _load();
    }
  }

  Future<void> _openHistoryMessage(SentMessage sent) async {
    final saved = await AppRoutes.openEditor(
      context,
      message: sent.message,
      prefillNumber: _number,
    );
    if (saved == true) {
      _dirty = true;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final theme = Theme.of(context);
    final number = _number;

    return PopScope(
      // Report back whether the Numbers tab needs to refresh its rows.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_dirty);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(number?.displayName ?? ''),
          actions: [
            if (number != null)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'label') _editLabel();
                  if (value == 'contact') _saveToContacts();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'label',
                    child: Row(
                      children: [
                        const Icon(Icons.label_outline_rounded, size: 20),
                        const SizedBox(width: 12),
                        Text(l10n.numLabelDialogTitle),
                      ],
                    ),
                  ),
                  if (!number.savedToContacts)
                    PopupMenuItem(
                      value: 'contact',
                      child: Row(
                        children: [
                          const Icon(Icons.person_add_alt, size: 20),
                          const SizedBox(width: 12),
                          Text(l10n.contactsSaveToContacts),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
        body: !_loaded
            ? const SkeletonList()
            : number == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NumberHeader(number: number),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Text(
                      l10n.numDetailHistory,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _history.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(
                                l10n.numDetailEmpty,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: _history.length,
                            itemBuilder: (context, index) => _HistoryTile(
                              sent: _history[index],
                              onTap: () => _openHistoryMessage(_history[index]),
                            ),
                          ),
                  ),
                ],
              ),
        floatingActionButton: number == null
            ? null
            : FloatingActionButton.extended(
                onPressed: _composeToThisNumber,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.msgNewFab),
              ),
      ),
    );
  }
}

class _NumberHeader extends StatelessWidget {
  const _NumberHeader({required this.number});

  final PhoneNumber number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.16),
            child: Icon(
              number.isLinkedToContact
                  ? Icons.contact_page_outlined
                  : Icons.person_outline_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(number.prettyNumber, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                if (number.isLinkedToContact &&
                    number.contactDisplayName != null)
                  Text(
                    l10n.contactsLinkedTo(number.contactDisplayName!),
                    style: theme.textTheme.bodySmall,
                  )
                else if (!number.hasLabel)
                  Text(l10n.numUnlabelled, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.sent, required this.onTap});

  final SentMessage sent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sent.message.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    DateFormat.yMMMd(locale).add_jm().format(sent.sentAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // The snapshot, not the current body: this is what the number
              // actually received.
              FormattedText(
                sent.bodySnapshot,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              if (sent.failed || sent.isStale) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      sent.failed
                          ? Icons.error_outline_rounded
                          : Icons.edit_note_rounded,
                      size: 14,
                      color: sent.failed
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      sent.failed ? l10n.numDetailFailed : l10n.numDetailEdited,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: sent.failed ? theme.colorScheme.error : null,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
