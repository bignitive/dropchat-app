import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DropChat'**
  String get appTitle;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get navNumbers;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get commonSelect;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get commonOpenSettings;

  /// No description provided for @commonNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get commonNever;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @msgTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get msgTitle;

  /// No description provided for @msgCountSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No messages} =1{1 saved} other{{count} saved}}'**
  String msgCountSaved(int count);

  /// No description provided for @msgEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No messages yet — tap to write your first one'**
  String get msgEmptyHint;

  /// No description provided for @msgNewFab.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get msgNewFab;

  /// No description provided for @msgResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get msgResend;

  /// No description provided for @msgEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get msgEdit;

  /// No description provided for @msgDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get msgDelete;

  /// No description provided for @msgNeverSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get msgNeverSent;

  /// No description provided for @msgSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String msgSentTo(String name);

  /// No description provided for @msgSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String msgSelectedCount(int count);

  /// No description provided for @msgDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this message?} other{Delete {count} messages?}}'**
  String msgDeleteConfirmTitle(int count);

  /// No description provided for @msgDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This message and its send history will be permanently deleted.} other{These {count} messages and their send history will be permanently deleted.}}'**
  String msgDeleteConfirmBody(int count);

  /// No description provided for @msgDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Message deleted} other{{count} messages deleted}}'**
  String msgDeleted(int count);

  /// No description provided for @editorTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get editorTitleNew;

  /// No description provided for @editorTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editorTitleEdit;

  /// No description provided for @editorLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get editorLabelHint;

  /// No description provided for @editorDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Message {date}'**
  String editorDefaultLabel(String date);

  /// No description provided for @editorBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your message…'**
  String get editorBodyHint;

  /// No description provided for @editorPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get editorPreview;

  /// No description provided for @editorPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your message will appear here'**
  String get editorPreviewEmpty;

  /// No description provided for @editorSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get editorSend;

  /// No description provided for @editorSaveOnly.
  ///
  /// In en, this message translates to:
  /// **'Save without sending'**
  String get editorSaveOnly;

  /// No description provided for @editorSaved.
  ///
  /// In en, this message translates to:
  /// **'Message saved'**
  String get editorSaved;

  /// No description provided for @editorSelectFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Select text to view text formatting options'**
  String get editorSelectFormatHint;

  /// No description provided for @fmtBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get fmtBold;

  /// No description provided for @fmtItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get fmtItalic;

  /// No description provided for @fmtStrike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get fmtStrike;

  /// No description provided for @fmtMono.
  ///
  /// In en, this message translates to:
  /// **'Monospace'**
  String get fmtMono;

  /// No description provided for @numTitle.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numTitle;

  /// No description provided for @numCountSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No numbers} =1{1 number} other{{count} numbers}}'**
  String numCountSaved(int count);

  /// No description provided for @numEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Numbers you send to will appear here'**
  String get numEmptyHint;

  /// No description provided for @numFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get numFieldLabel;

  /// No description provided for @numFieldHint.
  ///
  /// In en, this message translates to:
  /// **'812 3456 7890'**
  String get numFieldHint;

  /// No description provided for @numCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get numCountryCode;

  /// No description provided for @numLabelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Label'**
  String get numLabelDialogTitle;

  /// No description provided for @numLabelDialogHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mum, Work, Landlord'**
  String get numLabelDialogHint;

  /// No description provided for @numLabelCleared.
  ///
  /// In en, this message translates to:
  /// **'Label removed'**
  String get numLabelCleared;

  /// No description provided for @numUnlabelled.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get numUnlabelled;

  /// No description provided for @numSendCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Never sent} =1{Sent once} other{Sent {count} times}}'**
  String numSendCount(int count);

  /// No description provided for @numLastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent {date}'**
  String numLastSent(String date);

  /// No description provided for @numDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this number?'**
  String get numDeleteConfirmTitle;

  /// No description provided for @numDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The number and its send history will be removed. Your saved messages are kept.'**
  String get numDeleteConfirmBody;

  /// No description provided for @numDeleted.
  ///
  /// In en, this message translates to:
  /// **'Number deleted'**
  String get numDeleted;

  /// No description provided for @numDetailHistory.
  ///
  /// In en, this message translates to:
  /// **'Send history'**
  String get numDetailHistory;

  /// No description provided for @numDetailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been sent to this number yet'**
  String get numDetailEmpty;

  /// No description provided for @numDetailEdited.
  ///
  /// In en, this message translates to:
  /// **'Message edited since this was sent'**
  String get numDetailEdited;

  /// No description provided for @numDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open'**
  String get numDetailFailed;

  /// No description provided for @numNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New message to this number'**
  String get numNewMessage;

  /// No description provided for @sendInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get sendInvalidNumber;

  /// No description provided for @sendEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write a message first'**
  String get sendEmptyBody;

  /// No description provided for @sendOpenedInWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Opened in WhatsApp'**
  String get sendOpenedInWhatsapp;

  /// No description provided for @sendNoWhatsappTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open WhatsApp'**
  String get sendNoWhatsappTitle;

  /// No description provided for @sendNoWhatsappBody.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp doesn\'t seem to be installed. Your message has been saved, so nothing is lost.'**
  String get sendNoWhatsappBody;

  /// No description provided for @sendCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get sendCopyMessage;

  /// No description provided for @sendGetWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Get WhatsApp'**
  String get sendGetWhatsapp;

  /// No description provided for @sendCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get sendCopied;

  /// No description provided for @resendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resendTitle;

  /// No description provided for @resendToLast.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String resendToLast(String name);

  /// No description provided for @resendToNew.
  ///
  /// In en, this message translates to:
  /// **'Send to a different number'**
  String get resendToNew;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystemSubtitle;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get langSystem;

  /// No description provided for @langEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @langId.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get langId;

  /// No description provided for @settingsContactsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync labels with contacts'**
  String get settingsContactsSync;

  /// No description provided for @settingsContactsSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name saved numbers using your address book'**
  String get settingsContactsSyncSubtitle;

  /// No description provided for @settingsContactsSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsContactsSyncNow;

  /// No description provided for @settingsContactsSynced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No labels to update} =1{1 label updated} other{{count} labels updated}}'**
  String settingsContactsSynced(int count);

  /// No description provided for @settingsPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Privacy options'**
  String get settingsPrivacyOptions;

  /// No description provided for @settingsPrivacyOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your ad consent choices'**
  String get settingsPrivacyOptionsSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsRateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get settingsRateUs;

  /// No description provided for @settingsRateUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve by rating our app'**
  String get settingsRateUsSubtitle;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Us Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send us your suggestions and feedback'**
  String get settingsFeedbackSubtitle;

  /// No description provided for @feedbackEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Feedback for {appName}'**
  String feedbackEmailSubject(String appName);

  /// No description provided for @feedbackEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n\nI would like to share some feedback about {appName}:\n\n'**
  String feedbackEmailBody(String appName);

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open {target}'**
  String couldNotOpen(String target);

  /// No description provided for @contactsDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your contacts?'**
  String get contactsDisclosureTitle;

  /// No description provided for @contactsDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'DropChat can read your contacts to automatically label the numbers you save, and save new numbers back to your address book.\n\nContact data is only used on this device. It is never uploaded, shared, or sent anywhere.'**
  String get contactsDisclosureBody;

  /// No description provided for @contactsDisclosureAllow.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get contactsDisclosureAllow;

  /// No description provided for @contactsDisclosureDeny.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get contactsDisclosureDeny;

  /// No description provided for @contactsDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts permission needed'**
  String get contactsDeniedTitle;

  /// No description provided for @contactsDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'DropChat needs contacts access to label numbers. You can grant it in your device settings.'**
  String get contactsDeniedBody;

  /// No description provided for @contactsSaveToContacts.
  ///
  /// In en, this message translates to:
  /// **'Save to contacts'**
  String get contactsSaveToContacts;

  /// No description provided for @contactsSavedToContacts.
  ///
  /// In en, this message translates to:
  /// **'Saved to contacts'**
  String get contactsSavedToContacts;

  /// No description provided for @contactsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save to contacts'**
  String get contactsSaveFailed;

  /// No description provided for @contactsLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to {name}'**
  String contactsLinkedTo(String name);

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitTitle;

  /// No description provided for @exitBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure want to exit?'**
  String get exitBody;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirm;

  /// No description provided for @footerFrom.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get footerFrom;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'id':
      return AppL10nId();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
