import 'package:flutter/material.dart';

import '../ads/ad_policy.dart';
import '../data/models/message.dart';
import '../data/models/phone_number.dart';
import '../data/repositories/message_repository.dart';
import '../data/repositories/number_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../routes.dart';
import '../widgets/ad_interleaved_list.dart';
import '../widgets/dashed_empty_state.dart';
import '../widgets/message_list_tile.dart';
import '../widgets/resend_sheet.dart';
import '../widgets/skeleton_card.dart';
import 'home_shell.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => MessagesTabState();
}

class MessagesTabState extends State<MessagesTab> {
  List<Message> _messages = [];

  /// Numbers keyed by id, so a row can name where it was last sent without
  /// issuing a query per row.
  Map<int, PhoneNumber> _numbersById = {};

  bool _loaded = false;
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    reload();
  }

  /// Reloads from the database. Called by [HomeShell] when returning to this
  /// tab, since sending from elsewhere changes what these rows should show.
  Future<void> reload() async {
    final messages = await messageRepo.all();
    final numbers = await numberRepo.all();
    if (!mounted) return;
    setState(() {
      _messages = messages;
      _numbersById = {
        for (final entry in numbers)
          if (entry.number.id != null) entry.number.id!: entry.number,
      };
      _loaded = true;
      _selectedIds.removeWhere((id) => !messages.any((m) => m.id == id));
      if (_selectedIds.isEmpty) _selectionMode = false;
    });
  }

  /// Clears selection mode. Returns true if there was anything to clear, so
  /// the shell knows the back press was consumed.
  bool exitSelectionMode() {
    if (!_selectionMode) return false;
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
    return true;
  }

  void _toggleSelection(Message message) {
    final id = message.id;
    if (id == null) return;
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _selectionMode = false;
      } else {
        _selectedIds.add(id);
        _selectionMode = true;
      }
    });
  }

  Future<void> _openEditor({Message? message, PhoneNumber? prefill}) async {
    final saved = await AppRoutes.openEditor(
      context,
      message: message,
      prefillNumber: prefill,
    );
    if (saved == true) await reload();
  }

  Future<void> _resend(Message message) async {
    final lastNumber = message.lastNumberId == null
        ? null
        : _numbersById[message.lastNumberId];

    // Nothing to reuse: go straight to the picker rather than showing a sheet
    // with only one real option.
    if (lastNumber == null) {
      await _openEditor(message: message);
      return;
    }

    final choice = await showResendSheet(context, lastNumber: lastNumber);
    if (choice == null || !mounted) return;

    await _openEditor(
      message: message,
      prefill: choice == ResendChoice.lastNumber ? lastNumber : null,
    );
  }

  Future<void> _confirmDelete(List<Message> targets) async {
    final l10n = AppL10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.msgDeleteConfirmTitle(targets.length)),
        content: Text(l10n.msgDeleteConfirmBody(targets.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await messageRepo.deleteAll(targets.map((m) => m.id!).toList());
    if (!mounted) return;

    setState(() {
      _selectedIds.clear();
      _selectionMode = false;
    });
    await reload();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.msgDeleted(targets.length))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final theme = Theme.of(context);
    final selected = _messages
        .where((m) => _selectedIds.contains(m.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: _selectionMode
            ? Text(l10n.msgSelectedCount(_selectedIds.length))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.msgTitle),
                  if (_messages.isNotEmpty)
                    Text(
                      l10n.msgCountSaved(_messages.length),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
        actions: [
          if (_selectionMode) ...[
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: theme.colorScheme.error,
              tooltip: l10n.commonDelete,
              onPressed: selected.isEmpty
                  ? null
                  : () => _confirmDelete(selected),
            ),
            TextButton(
              onPressed: exitSelectionMode,
              child: Text(l10n.commonCancel),
            ),
          ] else
            SettingsAction(onContactsSynced: reload),
        ],
      ),
      body: !_loaded
          ? const Padding(
              padding: EdgeInsets.only(top: 4),
              child: SkeletonList(),
            )
          : _messages.isEmpty
          ? DashedEmptyState(
              message: l10n.msgEmptyHint,
              onTap: () => _openEditor(),
            )
          : AdInterleavedList<Message>(
              items: _messages,
              onRefresh: reload,
              interval: AdPolicy.messagesListAdInterval,
              itemBuilder: (context, message, _) {
                final lastNumber = message.lastNumberId == null
                    ? null
                    : _numbersById[message.lastNumberId];
                return MessageListTile(
                  key: ValueKey(message.id),
                  message: message,
                  lastNumberLabel: lastNumber?.displayName,
                  isSelectionMode: _selectionMode,
                  isSelected: _selectedIds.contains(message.id),
                  onSelectChanged: (_) => _toggleSelection(message),
                  onResend: () => _resend(message),
                  onEdit: () => _openEditor(message: message),
                  onDelete: () => _confirmDelete([message]),
                );
              },
            ),
      floatingActionButton: _selectionMode || !_loaded
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.msgNewFab),
            ),
    );
  }
}
