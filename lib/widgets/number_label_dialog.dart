import 'package:flutter/material.dart';

import '../data/models/phone_number.dart';
import '../l10n/generated/app_localizations.dart';

/// The label the user entered. A null [label] means "clear it".
class NumberLabelResult {
  const NumberLabelResult(this.label);

  final String? label;
}

/// Prompts for a number's label, like naming a contact.
///
/// Returns null if the user cancelled, which is distinct from returning a
/// result whose label is null — that means they deliberately cleared it.
Future<NumberLabelResult?> showNumberLabelDialog(
  BuildContext context, {
  required PhoneNumber number,
}) {
  return showDialog<NumberLabelResult>(
    context: context,
    builder: (ctx) => _NumberLabelDialog(number: number),
  );
}

/// Stateful so the [TextEditingController] is owned by an element that
/// outlives the dialog's exit transition.
///
/// The controller cannot be disposed off the `showDialog` future:
/// `TransitionRoute.didPop` completes that future as soon as the pop starts,
/// while the reverse animation is still running and this `TextField` is still
/// mounted — so disposing there throws "A TextEditingController was used after
/// being disposed" on both Save and Cancel. `State.dispose` runs only once the
/// route is actually gone.
class _NumberLabelDialog extends StatefulWidget {
  const _NumberLabelDialog({required this.number});

  final PhoneNumber number;

  @override
  State<_NumberLabelDialog> createState() => _NumberLabelDialogState();
}

class _NumberLabelDialogState extends State<_NumberLabelDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.number.label ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    Navigator.pop(context, NumberLabelResult(value.isEmpty ? null : value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    return AlertDialog(
      title: Text(l10n.numLabelDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.number.prettyNumber,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(hintText: l10n.numLabelDialogHint),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}
