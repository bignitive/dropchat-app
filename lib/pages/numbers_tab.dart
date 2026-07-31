import 'package:flutter/material.dart';

import '../ads/ad_policy.dart';
import '../data/models/phone_number.dart';
import '../data/repositories/number_repository.dart';
import '../l10n/generated/app_localizations.dart';
import '../routes.dart';
import '../widgets/ad_interleaved_list.dart';
import '../widgets/dashed_empty_state.dart';
import '../widgets/number_label_dialog.dart';
import '../widgets/number_list_tile.dart';
import '../widgets/skeleton_card.dart';
import 'home_shell.dart';

class NumbersTab extends StatefulWidget {
  const NumbersTab({super.key});

  @override
  State<NumbersTab> createState() => NumbersTabState();
}

class NumbersTabState extends State<NumbersTab> {
  List<NumberWithStats> _numbers = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final numbers = await numberRepo.all();
    if (!mounted) return;
    setState(() {
      _numbers = numbers;
      _loaded = true;
    });
  }

  Future<void> _editLabel(PhoneNumber number) async {
    final result = await showNumberLabelDialog(context, number: number);
    if (result == null || !mounted) return;

    await numberRepo.setLabel(
      number.id!,
      result.label,
      source: LabelSource.manual,
    );
    await reload();
  }

  Future<void> _confirmDelete(PhoneNumber number) async {
    final l10n = AppL10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.numDeleteConfirmTitle),
        content: Text(l10n.numDeleteConfirmBody),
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

    await numberRepo.delete(number.id!);
    await reload();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.numDeleted)));
  }

  Future<void> _openDetail(PhoneNumber number) async {
    final changed = await AppRoutes.openNumber(context, number.id!);
    if (changed == true) await reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.numTitle),
            if (_numbers.isNotEmpty)
              Text(
                l10n.numCountSaved(_numbers.length),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        actions: [SettingsAction(onContactsSynced: reload)],
      ),
      body: !_loaded
          ? const Padding(
              padding: EdgeInsets.only(top: 4),
              child: SkeletonList(),
            )
          : _numbers.isEmpty
          // No onTap: numbers appear as a side effect of sending, they
          // are not created directly here.
          ? DashedEmptyState(
              message: l10n.numEmptyHint,
              icon: Icons.person_outline_rounded,
            )
          : AdInterleavedList<NumberWithStats>(
              items: _numbers,
              onRefresh: reload,
              interval: AdPolicy.numbersListAdInterval,
              itemBuilder: (context, entry, _) => NumberListTile(
                key: ValueKey(entry.number.id),
                entry: entry,
                onTap: () => _openDetail(entry.number),
                onEditLabel: () => _editLabel(entry.number),
                onDelete: () => _confirmDelete(entry.number),
              ),
            ),
    );
  }
}
