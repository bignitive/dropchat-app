import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/phone_number.dart';
import '../l10n/generated/app_localizations.dart';

/// A row in the Numbers tab.
class NumberListTile extends StatelessWidget {
  const NumberListTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onEditLabel,
    required this.onDelete,
  });

  final NumberWithStats entry;
  final VoidCallback onTap;
  final VoidCallback onEditLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = entry.number;

    final subtitleParts = [
      l10n.numSendCount(entry.sendCount),
      if (entry.lastSentAt != null)
        l10n.numLastSent(DateFormat.yMMMd(locale).format(entry.lastSentAt!)),
    ];

    final initials = number.hasLabel ? _initials(number.label!) : null;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.16,
                ),
                child: initials != null
                    ? Text(
                        initials,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Icon(
                        Icons.person_outline_rounded,
                        size: 22,
                        color: theme.colorScheme.primary,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            number.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (number.labelSource == LabelSource.contact) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.sync_rounded,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ],
                    ),
                    // Only worth repeating the number when the title above is
                    // a label rather than the number itself.
                    if (number.hasLabel)
                      Text(
                        number.prettyNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                onSelected: (value) {
                  if (value == 'label') onEditLabel();
                  if (value == 'delete') onDelete();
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
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 12),
                        Text(l10n.commonDelete),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Up to two initials from a label, e.g. "John Doe" -> "JD", "John" -> "J".
  String? _initials(String label) {
    final words = label.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w[0].toUpperCase()).join();
    return letters.isEmpty ? null : letters;
  }
}
