import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/country_codes.dart';
import '../data/models/phone_number.dart';
import '../l10n/generated/app_localizations.dart';

/// Country-code dropdown plus phone field, with one-tap chips for numbers the
/// user has already sent to.
class NumberPickerField extends StatelessWidget {
  const NumberPickerField({
    super.key,
    required this.dialCode,
    required this.controller,
    required this.onDialCodeChanged,
    this.recents = const [],
    this.errorText,
    this.autofocus = false,
  });

  final String dialCode;
  final TextEditingController controller;
  final ValueChanged<String> onDialCodeChanged;

  /// Recently used numbers, offered as shortcuts above the field.
  final List<PhoneNumber> recents;

  final String? errorText;
  final bool autofocus;

  void _applyRecent(PhoneNumber number) {
    onDialCodeChanged(number.countryCode);
    controller.value = TextEditingValue(
      text: number.nationalNumber,
      selection: TextSelection.collapsed(offset: number.nationalNumber.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recents.isNotEmpty) ...[
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recents.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final number = recents[index];
                return ActionChip(
                  label: Text(number.displayName),
                  avatar: const Icon(Icons.history_rounded, size: 16),
                  onPressed: () => _applyRecent(number),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 124,
              child: DropdownButtonFormField<String>(
                initialValue: countryCodeFor(dialCode).dialCode,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.numCountryCode,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                ),
                items: [
                  for (final country in countryCodes)
                    DropdownMenuItem(
                      value: country.dialCode,
                      child: Text(
                        country.label,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onDialCodeChanged(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: autofocus,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  // Digits plus the separators people naturally type; the
                  // normaliser strips them anyway, but rejecting letters here
                  // stops obviously bad input at the source.
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 ()\-+]')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.numFieldLabel,
                  hintText: l10n.numFieldHint,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: errorText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
