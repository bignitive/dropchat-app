// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DropChat';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNumbers => 'Numbers';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSelect => 'Select';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonNever => 'Never';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get msgTitle => 'Messages';

  @override
  String msgCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved',
      one: '1 saved',
      zero: 'No messages',
    );
    return '$_temp0';
  }

  @override
  String get msgEmptyHint => 'No messages yet — tap to write your first one';

  @override
  String get msgNewFab => 'New message';

  @override
  String get msgResend => 'Resend';

  @override
  String get msgEdit => 'Edit';

  @override
  String get msgDelete => 'Delete';

  @override
  String get msgNeverSent => 'Not sent yet';

  @override
  String msgSentTo(String name) {
    return 'Sent to $name';
  }

  @override
  String msgSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String msgDeleteConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count messages?',
      one: 'Delete this message?',
    );
    return '$_temp0';
  }

  @override
  String msgDeleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'These $count messages and their send history will be permanently deleted.',
      one: 'This message and its send history will be permanently deleted.',
    );
    return '$_temp0';
  }

  @override
  String msgDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages deleted',
      one: 'Message deleted',
    );
    return '$_temp0';
  }

  @override
  String get editorTitleNew => 'New message';

  @override
  String get editorTitleEdit => 'Edit message';

  @override
  String get editorLabelHint => 'Label';

  @override
  String editorDefaultLabel(String date) {
    return 'Message $date';
  }

  @override
  String get editorBodyHint => 'Write your message…';

  @override
  String get editorPreview => 'Preview';

  @override
  String get editorPreviewEmpty => 'Your message will appear here';

  @override
  String get editorSend => 'Send';

  @override
  String get editorSaveOnly => 'Save without sending';

  @override
  String get editorSaved => 'Message saved';

  @override
  String get editorSelectFormatHint =>
      'Select text to view text formatting options';

  @override
  String get fmtBold => 'Bold';

  @override
  String get fmtItalic => 'Italic';

  @override
  String get fmtStrike => 'Strikethrough';

  @override
  String get fmtMono => 'Monospace';

  @override
  String get numTitle => 'Numbers';

  @override
  String numCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
      zero: 'No numbers',
    );
    return '$_temp0';
  }

  @override
  String get numEmptyHint => 'Numbers you send to will appear here';

  @override
  String get numFieldLabel => 'Phone number';

  @override
  String get numFieldHint => '812 3456 7890';

  @override
  String get numCountryCode => 'Code';

  @override
  String get numLabelDialogTitle => 'Set Label';

  @override
  String get numLabelDialogHint => 'e.g. Mum, Work, Landlord';

  @override
  String get numLabelCleared => 'Label removed';

  @override
  String get numUnlabelled => 'No label';

  @override
  String numSendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent $count times',
      one: 'Sent once',
      zero: 'Never sent',
    );
    return '$_temp0';
  }

  @override
  String numLastSent(String date) {
    return 'Last sent $date';
  }

  @override
  String get numDeleteConfirmTitle => 'Delete this number?';

  @override
  String get numDeleteConfirmBody =>
      'The number and its send history will be removed. Your saved messages are kept.';

  @override
  String get numDeleted => 'Number deleted';

  @override
  String get numDetailHistory => 'Send history';

  @override
  String get numDetailEmpty => 'Nothing has been sent to this number yet';

  @override
  String get numDetailEdited => 'Message edited since this was sent';

  @override
  String get numDetailFailed => 'Failed to open';

  @override
  String get numNewMessage => 'New message to this number';

  @override
  String get sendInvalidNumber => 'Enter a valid phone number';

  @override
  String get sendEmptyBody => 'Write a message first';

  @override
  String get sendOpenedInWhatsapp => 'Opened in WhatsApp';

  @override
  String get sendNoWhatsappTitle => 'Couldn\'t open WhatsApp';

  @override
  String get sendNoWhatsappBody =>
      'WhatsApp doesn\'t seem to be installed. Your message has been saved, so nothing is lost.';

  @override
  String get sendCopyMessage => 'Copy message';

  @override
  String get sendGetWhatsapp => 'Get WhatsApp';

  @override
  String get sendCopied => 'Message copied';

  @override
  String get resendTitle => 'Send again';

  @override
  String resendToLast(String name) {
    return 'Send to $name';
  }

  @override
  String get resendToNew => 'Send to a different number';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystemSubtitle => 'System';

  @override
  String get langSystem => 'System default';

  @override
  String get langEn => 'English';

  @override
  String get langId => 'Bahasa Indonesia';

  @override
  String get settingsContactsSync => 'Sync labels with contacts';

  @override
  String get settingsContactsSyncSubtitle =>
      'Name saved numbers using your address book';

  @override
  String get settingsContactsSyncNow => 'Sync now';

  @override
  String settingsContactsSynced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels updated',
      one: '1 label updated',
      zero: 'No labels to update',
    );
    return '$_temp0';
  }

  @override
  String get settingsPrivacyOptions => 'Privacy options';

  @override
  String get settingsPrivacyOptionsSubtitle => 'Manage your ad consent choices';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsRateUs => 'Rate Us';

  @override
  String get settingsRateUsSubtitle => 'Help us improve by rating our app';

  @override
  String get settingsFeedback => 'Send Us Feedback';

  @override
  String get settingsFeedbackSubtitle =>
      'Send us your suggestions and feedback';

  @override
  String feedbackEmailSubject(String appName) {
    return 'Feedback for $appName';
  }

  @override
  String feedbackEmailBody(String appName) {
    return 'Hello,\n\nI would like to share some feedback about $appName:\n\n';
  }

  @override
  String couldNotOpen(String target) {
    return 'Could not open $target';
  }

  @override
  String get contactsDisclosureTitle => 'Use your contacts?';

  @override
  String get contactsDisclosureBody =>
      'DropChat can read your contacts to automatically label the numbers you save, and save new numbers back to your address book.\n\nContact data is only used on this device. It is never uploaded, shared, or sent anywhere.';

  @override
  String get contactsDisclosureAllow => 'Continue';

  @override
  String get contactsDisclosureDeny => 'Not now';

  @override
  String get contactsDeniedTitle => 'Contacts permission needed';

  @override
  String get contactsDeniedBody =>
      'DropChat needs contacts access to label numbers. You can grant it in your device settings.';

  @override
  String get contactsSaveToContacts => 'Save to contacts';

  @override
  String get contactsSavedToContacts => 'Saved to contacts';

  @override
  String get contactsSaveFailed => 'Couldn\'t save to contacts';

  @override
  String contactsLinkedTo(String name) {
    return 'Linked to $name';
  }

  @override
  String get exitTitle => 'Exit';

  @override
  String get exitBody => 'Are you sure want to exit?';

  @override
  String get exitConfirm => 'Exit';

  @override
  String get footerFrom => 'from';

  @override
  String get adLabel => 'Ad';
}
