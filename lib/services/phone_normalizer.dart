/// Canonicalises user-typed phone numbers so the same person is never stored
/// twice as `0812…`, `+62812…` and `62812…`.
class PhoneNormalizer {
  PhoneNormalizer._();

  /// Shortest and longest plausible full number, digits only. E.164 caps the
  /// total at 15; 7 is below any real country code + subscriber pair.
  static const int minDigits = 7;
  static const int maxDigits = 15;

  static final _nonDigits = RegExp(r'\D');

  /// Strips everything that is not a digit.
  static String digitsOnly(String input) => input.replaceAll(_nonDigits, '');

  /// The shortest thing we will treat as a subscriber number when deciding
  /// whether a leading country code was duplicated.
  static const _minSubscriberDigits = 6;

  /// Normalises the national part of a number, given its country code.
  ///
  /// Handles the three ways people type a local number:
  ///   `0812…`   trunk prefix, dropped
  ///   `62812…`  country code repeated in the national field, dropped
  ///   `812…`    already national
  ///
  /// The middle case is a heuristic, and without per-country metadata it
  /// cannot be perfect: a national number that genuinely begins with its own
  /// country code (an Indian `9123…` under `+91`) is indistinguishable from a
  /// pasted international one. We accept that, because it is impossible for
  /// the primary market — Indonesian mobile numbers always start with 8, never
  /// 62 — and only strip when enough digits remain to still be a real number.
  /// Switch to `libphonenumber` if other locales become important.
  static String nationalPart(String countryCode, String rawNational) {
    var digits = digitsOnly(rawNational);
    final cc = digitsOnly(countryCode);

    if (cc.isNotEmpty &&
        digits.startsWith(cc) &&
        digits.length - cc.length >= _minSubscriberDigits) {
      digits = digits.substring(cc.length);
    }

    // Trunk prefix. Applied after the country-code strip so `06212…` works.
    while (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    return digits;
  }

  /// Builds the canonical `+<cc><national>` form, or null when the result
  /// could not be a real number.
  static String? toE164(String countryCode, String rawNational) {
    final cc = digitsOnly(countryCode);
    final national = nationalPart(countryCode, rawNational);
    if (cc.isEmpty || national.isEmpty) return null;

    final total = cc.length + national.length;
    if (total < minDigits || total > maxDigits) return null;

    return '+$cc$national';
  }

  /// The digit string `wa.me` expects — E.164 without the leading `+`.
  static String? toWhatsAppDigits(String countryCode, String rawNational) {
    return toE164(countryCode, rawNational)?.substring(1);
  }

  /// The trailing digits used to match a stored number against a device
  /// contact, whose formatting we do not control.
  ///
  /// Nine digits is the sweet spot: long enough that collisions between real
  /// subscribers are vanishingly unlikely, short enough to survive a contact
  /// saved without its country code.
  static String matchKey(String anyFormat) {
    final digits = digitsOnly(anyFormat);
    return digits.length <= 9 ? digits : digits.substring(digits.length - 9);
  }

  /// Groups a national number into readable blocks for display,
  /// e.g. `+62 812 3456 7890`.
  static String pretty(String e164) {
    if (!e164.startsWith('+')) return e164;
    final digits = e164.substring(1);
    if (digits.length < 6) return e164;

    final buffer = StringBuffer('+');
    for (var i = 0; i < digits.length; i++) {
      // Break after the country code, then every four digits.
      if (i == 2 || (i > 2 && (i - 2) % 4 == 0)) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
