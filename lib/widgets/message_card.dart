import 'package:flutter/material.dart';
import '../models/message.dart';
import './formatted_text.dart';
import 'package:intl/intl.dart';

class MessageCard extends StatelessWidget {
  final Message message;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final bool isSelectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectChanged;

  const MessageCard({
    super.key,
    required this.message,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onSelectChanged,
  });

  /// Relative time like "2h ago", falls back to a formatted date.
  String _relativeTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return "just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    if (diff.inDays < 7) return "${diff.inDays}d ago";
    return DateFormat.yMMMd().format(time);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final updatedTime = DateTime.tryParse(message.updatedAt);
    final timeLabel =
        updatedTime != null
            ? _relativeTime(updatedTime.toLocal())
            : message.updatedAt;

    final initial =
        message.title.trim().isNotEmpty
            ? message.title.trim()[0].toUpperCase()
            : "?";

    return Card(
      child: InkWell(
        onTap: isSelectionMode
            ? () => onSelectChanged?.call(!isSelected)
            : onEdit,
        onLongPress:
            isSelectionMode ? null : () => _showDeleteConfirmation(context),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox in selection mode, avatar otherwise
              if (isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: onSelectChanged,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 12),

              // Title, body preview, time.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            message.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(timeLabel, style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FormattedText(
                      message.body,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Share button (replaces three-dot menu)
              if (!isSelectionMode)
                IconButton(
                  icon: Icon(
                    Icons.share_rounded,
                    color: colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  onPressed: onShare,
                  tooltip: "Share",
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Delete chat?"),
            content: Text(
              '"${message.title}" will be permanently deleted.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  onDelete();
                },
                child: const Text("Delete"),
              ),
            ],
          ),
    );
  }
}