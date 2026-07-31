import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/message.dart';
import '../l10n/generated/app_localizations.dart';
import 'formatted_text.dart';

/// A row in the Messages tab: label, formatted preview, and row actions.
class MessageListTile extends StatelessWidget {
  const MessageListTile({
    super.key,
    required this.message,
    required this.onResend,
    required this.onEdit,
    required this.onDelete,
    this.lastNumberLabel,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onSelectChanged,
  });

  final Message message;
  final VoidCallback onResend;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Display name of the number this went to last, if any.
  final String? lastNumberLabel;

  final bool isSelectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    final subtitle = message.hasBeenSent && lastNumberLabel != null
        ? l10n.msgSentTo(lastNumberLabel!)
        : l10n.msgNeverSent;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isSelectionMode
            ? () => onSelectChanged?.call(!isSelected)
            : onEdit,
        onLongPress: isSelectionMode ? null : () => onSelectChanged?.call(true),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isSelectionMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, top: 2),
                      child: Checkbox(
                        value: isSelected,
                        onChanged: onSelectChanged,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 2),
                    child: Text(
                      // Explicit locale so dates follow the language setting
                      // instead of the device default.
                      DateFormat.MMMd(locale).format(message.updatedAt),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FormattedText(
                message.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              if (!isSelectionMode) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: onResend,
                      icon: const Icon(Icons.send_rounded, size: 20),
                      tooltip: l10n.msgResend,
                    ),
                    IconButton(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: l10n.msgEdit,
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      tooltip: l10n.msgDelete,
                      color: theme.colorScheme.error,
                    ),
                  ],
                ),
              ] else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
