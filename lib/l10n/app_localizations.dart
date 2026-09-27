import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Escape Call'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @newCall.
  ///
  /// In en, this message translates to:
  /// **'New call'**
  String get newCall;

  /// No description provided for @noUpcomingCalls.
  ///
  /// In en, this message translates to:
  /// **'No upcoming calls'**
  String get noUpcomingCalls;

  /// No description provided for @noUpcomingCallsHint.
  ///
  /// In en, this message translates to:
  /// **'Schedule a fake call with a caller, ringtone, and time. It will appear here until it rings or you cancel it.'**
  String get noUpcomingCallsHint;

  /// No description provided for @upcomingScheduledCalls.
  ///
  /// In en, this message translates to:
  /// **'Upcoming scheduled calls'**
  String get upcomingScheduledCalls;

  /// No description provided for @cancelScheduledCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel scheduled call?'**
  String get cancelScheduledCallTitle;

  /// No description provided for @cancelScheduledCallBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the fake call from {name} and cancels its notification.'**
  String cancelScheduledCallBody(String name);

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @cancelCall.
  ///
  /// In en, this message translates to:
  /// **'Cancel call'**
  String get cancelCall;

  /// No description provided for @cancelledCallFrom.
  ///
  /// In en, this message translates to:
  /// **'Cancelled call from {name}'**
  String cancelledCallFrom(String name);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @previewNow.
  ///
  /// In en, this message translates to:
  /// **'Preview now'**
  String get previewNow;

  /// No description provided for @newFakeCall.
  ///
  /// In en, this message translates to:
  /// **'New fake call'**
  String get newFakeCall;

  /// No description provided for @editFakeCall.
  ///
  /// In en, this message translates to:
  /// **'Edit fake call'**
  String get editFakeCall;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @callType.
  ///
  /// In en, this message translates to:
  /// **'Call type'**
  String get callType;

  /// No description provided for @chooseCallerFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Choose caller from contacts'**
  String get chooseCallerFromContacts;

  /// No description provided for @openingContacts.
  ///
  /// In en, this message translates to:
  /// **'Opening contacts…'**
  String get openingContacts;

  /// No description provided for @contactsPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Uses the system contact picker — only the contact you select is shared with the app.'**
  String get contactsPickerHint;

  /// No description provided for @callerName.
  ///
  /// In en, this message translates to:
  /// **'Caller name'**
  String get callerName;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to type the caller name'**
  String get nameHint;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a value'**
  String get enterValue;

  /// No description provided for @callerNumber.
  ///
  /// In en, this message translates to:
  /// **'Caller number'**
  String get callerNumber;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @scheduleDateTime.
  ///
  /// In en, this message translates to:
  /// **'Schedule date & time'**
  String get scheduleDateTime;

  /// No description provided for @backgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get backgroundColor;

  /// No description provided for @dualSimLook.
  ///
  /// In en, this message translates to:
  /// **'Dual SIM look'**
  String get dualSimLook;

  /// No description provided for @dualSimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows a cosmetic SIM badge on the call screen'**
  String get dualSimSubtitle;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get nightMode;

  /// No description provided for @nightModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Darker styling on the fake call screen'**
  String get nightModeSubtitle;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @pickFutureTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a schedule time in the future.'**
  String get pickFutureTime;

  /// No description provided for @scheduledFakeCallFrom.
  ///
  /// In en, this message translates to:
  /// **'Scheduled fake call from {name}'**
  String scheduledFakeCallFrom(String name);

  /// No description provided for @updatedAndRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Updated and rescheduled {name}'**
  String updatedAndRescheduled(String name);

  /// No description provided for @savedButSchedulingFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved profile, but scheduling failed: {message}'**
  String savedButSchedulingFailed(String message);

  /// No description provided for @couldNotOpenContacts.
  ///
  /// In en, this message translates to:
  /// **'Could not open contacts: {error}'**
  String couldNotOpenContacts(String error);

  /// No description provided for @ringtone.
  ///
  /// In en, this message translates to:
  /// **'Ringtone'**
  String get ringtone;

  /// No description provided for @ringtoneHint.
  ///
  /// In en, this message translates to:
  /// **'Bundled tones, or pick one from this device.'**
  String get ringtoneHint;

  /// No description provided for @bundled.
  ///
  /// In en, this message translates to:
  /// **'Bundled'**
  String get bundled;

  /// No description provided for @fromDevice.
  ///
  /// In en, this message translates to:
  /// **'From device'**
  String get fromDevice;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @chooseDeviceRingtone.
  ///
  /// In en, this message translates to:
  /// **'Choose device ringtone'**
  String get chooseDeviceRingtone;

  /// No description provided for @ringtoneEscapeDefault.
  ///
  /// In en, this message translates to:
  /// **'Escape Default'**
  String get ringtoneEscapeDefault;

  /// No description provided for @ringtoneClassicPulse.
  ///
  /// In en, this message translates to:
  /// **'Classic Pulse'**
  String get ringtoneClassicPulse;

  /// No description provided for @ringtoneSoftChime.
  ///
  /// In en, this message translates to:
  /// **'Soft Chime'**
  String get ringtoneSoftChime;

  /// No description provided for @ringtoneMessenger.
  ///
  /// In en, this message translates to:
  /// **'Messenger'**
  String get ringtoneMessenger;

  /// No description provided for @ringtoneCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom ringtone'**
  String get ringtoneCustom;

  /// No description provided for @customVoice.
  ///
  /// In en, this message translates to:
  /// **'Custom voice'**
  String get customVoice;

  /// No description provided for @customVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Optional clip played after the fake call is answered.'**
  String get customVoiceHint;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording  {time}'**
  String recording(String time);

  /// No description provided for @voiceClipReady.
  ///
  /// In en, this message translates to:
  /// **'Voice clip ready'**
  String get voiceClipReady;

  /// No description provided for @noCustomVoiceYet.
  ///
  /// In en, this message translates to:
  /// **'No custom voice yet'**
  String get noCustomVoiceYet;

  /// No description provided for @removeRecording.
  ///
  /// In en, this message translates to:
  /// **'Remove recording'**
  String get removeRecording;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @recordCustomVoice.
  ///
  /// In en, this message translates to:
  /// **'Record custom voice'**
  String get recordCustomVoice;

  /// No description provided for @micAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone access'**
  String get micAccessTitle;

  /// No description provided for @micAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Escape Call needs the microphone so you can record a short custom voice clip that plays when you answer the fake call.\n\nAudio stays on this device — nothing is uploaded.'**
  String get micAccessBody;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @micBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone blocked'**
  String get micBlockedTitle;

  /// No description provided for @micBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is turned off for Escape Call. You can enable it in system settings to record a custom voice.'**
  String get micBlockedBody;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @micPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to record.'**
  String get micPermissionRequired;

  /// No description provided for @recordingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Recording was empty — try again.'**
  String get recordingEmpty;

  /// No description provided for @couldNotStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Could not start recording: {error}'**
  String couldNotStartRecording(String error);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @darkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the dark theme across the app'**
  String get darkModeSubtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @defaultRingtone.
  ///
  /// In en, this message translates to:
  /// **'Default ringtone'**
  String get defaultRingtone;

  /// No description provided for @defaultRingtoneHint.
  ///
  /// In en, this message translates to:
  /// **'Used when creating a new fake call.'**
  String get defaultRingtoneHint;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @opensInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser'**
  String get opensInBrowser;

  /// No description provided for @aboutPrivacyBlurb.
  ///
  /// In en, this message translates to:
  /// **'Escape Call stores everything on this device. There is no account, login, or cloud sync.'**
  String get aboutPrivacyBlurb;

  /// No description provided for @couldNotOpenPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open privacy policy link.'**
  String get couldNotOpenPrivacyLink;

  /// No description provided for @callTypePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone call'**
  String get callTypePhone;

  /// No description provided for @callTypePhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get callTypePhoneShort;

  /// No description provided for @callTypeWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get callTypeWhatsApp;

  /// No description provided for @callTypeMessenger.
  ///
  /// In en, this message translates to:
  /// **'Messenger'**
  String get callTypeMessenger;

  /// No description provided for @incomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get incomingCall;

  /// No description provided for @whatsappVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp voice call'**
  String get whatsappVoiceCall;

  /// No description provided for @messengerVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Messenger voice call'**
  String get messengerVoiceCall;

  /// No description provided for @audioCallFromMessenger.
  ///
  /// In en, this message translates to:
  /// **'Audio call from Messenger'**
  String get audioCallFromMessenger;

  /// No description provided for @onCall.
  ///
  /// In en, this message translates to:
  /// **'On call'**
  String get onCall;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @swipeUpToAccept.
  ///
  /// In en, this message translates to:
  /// **'Swipe up to accept'**
  String get swipeUpToAccept;

  /// No description provided for @slideToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Slide to answer'**
  String get slideToAnswer;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @sim1.
  ///
  /// In en, this message translates to:
  /// **'SIM 1'**
  String get sim1;

  /// No description provided for @unknownCaller.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownCaller;

  /// No description provided for @allowNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotificationsTitle;

  /// No description provided for @allowNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Escape Call needs notification permission so your scheduled fake call can alert you at the right time — including when the app is in the background.'**
  String get allowNotificationsBody;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @allowExactAlarmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get allowExactAlarmsTitle;

  /// No description provided for @allowExactAlarmsBody.
  ///
  /// In en, this message translates to:
  /// **'On Android 12 and newer, Escape Call needs the \"Alarms & reminders\" permission so the fake call fires at the precise time you chose — even if the phone is in Doze / battery saver.\n\nYou will be taken to system settings to turn this on for Escape Call.'**
  String get allowExactAlarmsBody;

  /// No description provided for @allowFullScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow full-screen calls'**
  String get allowFullScreenTitle;

  /// No description provided for @allowFullScreenBody.
  ///
  /// In en, this message translates to:
  /// **'To open the fake call over the lock screen like a real phone call, Android needs the full-screen intent permission (required on Android 14+).\n\nYou will be taken to system settings to allow this for Escape Call.'**
  String get allowFullScreenBody;

  /// No description provided for @permissionStillRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission still required'**
  String get permissionStillRequiredTitle;

  /// No description provided for @permissionStillRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'These permissions are still off, so the fake call cannot be scheduled reliably:\n\n• {labels}'**
  String permissionStillRequiredBody(String labels);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @permNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permNotifications;

  /// No description provided for @permExactAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms & reminders (exact alarms)'**
  String get permExactAlarms;

  /// No description provided for @permFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full-screen notifications'**
  String get permFullScreen;

  /// No description provided for @requiredPermissionsNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Required permissions were not granted.'**
  String get requiredPermissionsNotGranted;

  /// No description provided for @unableToScheduleInactive.
  ///
  /// In en, this message translates to:
  /// **'Unable to schedule — screen is no longer active.'**
  String get unableToScheduleInactive;

  /// No description provided for @exactAlarmsNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are not allowed. Enable Alarms & reminders in settings.'**
  String get exactAlarmsNotAllowed;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled for this app.'**
  String get notificationsDisabled;

  /// No description provided for @fullScreenRequired.
  ///
  /// In en, this message translates to:
  /// **'Full-screen intent permission is required for lock-screen calls.'**
  String get fullScreenRequired;

  /// No description provided for @failedToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Failed to schedule fake call.'**
  String get failedToSchedule;

  /// No description provided for @unableToRescheduleInactive.
  ///
  /// In en, this message translates to:
  /// **'Unable to reschedule — screen is no longer active.'**
  String get unableToRescheduleInactive;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
