import 'package:dropchat/services/phone_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('toE164', () {
    test('the ways people type one Indonesian number all agree', () {
      const expected = '+628123456789';
      for (final input in [
        '8123456789',
        '08123456789',
        '628123456789',
        '0812-3456-789',
        '0812 3456 789',
        '+62 812 3456 789',
        '(0812) 3456789',
      ]) {
        expect(
          PhoneNormalizer.toE164('+62', input),
          expected,
          reason: 'input "$input" should normalise to $expected',
        );
      }
    });

    test('handles a country code given without a plus', () {
      expect(PhoneNormalizer.toE164('62', '08123456789'), '+628123456789');
    });

    test('strips a trunk prefix left over after the country code', () {
      expect(PhoneNormalizer.toE164('+62', '6208123456789'), '+628123456789');
    });

    test('rejects input that cannot be a real number', () {
      expect(PhoneNormalizer.toE164('+62', ''), isNull);
      expect(PhoneNormalizer.toE164('+62', '0'), isNull);
      expect(PhoneNormalizer.toE164('+62', 'abc'), isNull);
      expect(PhoneNormalizer.toE164('', '8123456789'), isNull);
      expect(PhoneNormalizer.toE164('+62', '12'), isNull, reason: 'too short');
      expect(
        PhoneNormalizer.toE164('+62', '1234567890123456'),
        isNull,
        reason: 'longer than E.164 allows',
      );
    });

    test('does not swallow a number that merely starts like its country code', () {
      // 62 is a legitimate start to this US national number and must survive.
      expect(PhoneNormalizer.toE164('+1', '6212345678'), '+16212345678');
    });

    test('never strips a country code down to a stub of a number', () {
      // '+62' with '62812' must not become '+62812' -> the remainder is too
      // short to be a subscriber number, so it is treated as national.
      expect(PhoneNormalizer.toE164('+62', '62812'), '+6262812');
    });

    test('known limitation: a national number starting with its own country '
        'code is treated as international', () {
      // Documented, not desired. An Indian +91 number beginning 91 is
      // ambiguous without per-country length metadata; see nationalPart().
      expect(PhoneNormalizer.toE164('+91', '9123456789'), '+9123456789');
    });
  });

  group('toWhatsAppDigits', () {
    test('is the E.164 form without the plus', () {
      expect(PhoneNormalizer.toWhatsAppDigits('+62', '08123456789'),
          '628123456789');
    });

    test('propagates invalid input as null', () {
      expect(PhoneNormalizer.toWhatsAppDigits('+62', 'nope'), isNull);
    });
  });

  group('matchKey', () {
    test('matches the same subscriber across contact formats', () {
      final key = PhoneNormalizer.matchKey('+62 812-3456-789');
      expect(PhoneNormalizer.matchKey('08123456789'), key);
      expect(PhoneNormalizer.matchKey('628123456789'), key);
      expect(PhoneNormalizer.matchKey('8123456789'), key);
    });

    test('keeps short numbers whole rather than padding them', () {
      expect(PhoneNormalizer.matchKey('12345'), '12345');
    });

    test('distinguishes genuinely different numbers', () {
      expect(
        PhoneNormalizer.matchKey('+628123456789'),
        isNot(PhoneNormalizer.matchKey('+628123456780')),
      );
    });
  });

  group('pretty', () {
    test('groups into a country code then blocks of four', () {
      expect(PhoneNormalizer.pretty('+628123456789'), '+62 8123 4567 89');
    });

    test('leaves anything it cannot parse alone', () {
      expect(PhoneNormalizer.pretty('12345'), '12345');
    });
  });
}
