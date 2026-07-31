/// A dialling code offered in the number picker.
class CountryCode {
  const CountryCode(this.flag, this.dialCode, this.name);

  final String flag;
  final String dialCode;
  final String name;

  String get label => '$flag $dialCode';
}

/// Default selection — the app's primary market.
const String defaultDialCode = '+62';

/// Common dialling codes, most-used first.
const List<CountryCode> countryCodes = [
  CountryCode('🇮🇩', '+62', 'Indonesia'),
  CountryCode('🇺🇸', '+1', 'US / Canada'),
  CountryCode('🇬🇧', '+44', 'United Kingdom'),
  CountryCode('🇦🇺', '+61', 'Australia'),
  CountryCode('🇩🇪', '+49', 'Germany'),
  CountryCode('🇫🇷', '+33', 'France'),
  CountryCode('🇳🇱', '+31', 'Netherlands'),
  CountryCode('🇯🇵', '+81', 'Japan'),
  CountryCode('🇰🇷', '+82', 'South Korea'),
  CountryCode('🇨🇳', '+86', 'China'),
  CountryCode('🇸🇬', '+65', 'Singapore'),
  CountryCode('🇲🇾', '+60', 'Malaysia'),
  CountryCode('🇵🇭', '+63', 'Philippines'),
  CountryCode('🇹🇭', '+66', 'Thailand'),
  CountryCode('🇻🇳', '+84', 'Vietnam'),
  CountryCode('🇮🇳', '+91', 'India'),
  CountryCode('🇷🇺', '+7', 'Russia'),
  CountryCode('🇧🇷', '+55', 'Brazil'),
  CountryCode('🇲🇽', '+52', 'Mexico'),
  CountryCode('🇿🇦', '+27', 'South Africa'),
  CountryCode('🇸🇦', '+966', 'Saudi Arabia'),
  CountryCode('🇦🇪', '+971', 'UAE'),
  CountryCode('🇹🇷', '+90', 'Türkiye'),
  CountryCode('🇪🇬', '+20', 'Egypt'),
  CountryCode('🇳🇬', '+234', 'Nigeria'),
  CountryCode('🇵🇰', '+92', 'Pakistan'),
  CountryCode('🇧🇩', '+880', 'Bangladesh'),
  CountryCode('🇪🇸', '+34', 'Spain'),
  CountryCode('🇮🇹', '+39', 'Italy'),
  CountryCode('🇵🇹', '+351', 'Portugal'),
];

/// Finds a known code, falling back to Indonesia so the picker always has a
/// valid selection even if a stored value is no longer in the list.
CountryCode countryCodeFor(String dialCode) => countryCodes.firstWhere(
  (c) => c.dialCode == dialCode,
  orElse: () => countryCodes.first,
);
