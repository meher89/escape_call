// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Escape Call';

  @override
  String get settings => 'Settings';

  @override
  String get newCall => 'New call';

  @override
  String get noUpcomingCalls => 'No upcoming calls';

  @override
  String get noUpcomingCallsHint =>
      'Schedule a fake call with a caller, ringtone, and time. It will appear here until it rings or you cancel it.';

  @override
  String get upcomingScheduledCalls => 'Upcoming scheduled calls';

  @override
  String get cancelScheduledCallTitle => 'Cancel scheduled call?';

  @override
  String cancelScheduledCallBody(String name) {
    return 'This removes the fake call from $name and cancels its notification.';
  }

  @override
  String get keep => 'Keep';

  @override
  String get cancelCall => 'Cancel call';

  @override
  String cancelledCallFrom(String name) {
    return 'Cancelled call from $name';
  }

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get previewNow => 'Preview now';

  @override
  String get newFakeCall => 'New fake call';

  @override
  String get editFakeCall => 'Edit fake call';

  @override
  String get save => 'Save';

  @override
  String get callType => 'Call type';

  @override
  String get chooseCallerFromContacts => 'Choose caller from contacts';

  @override
  String get openingContacts => 'Opening contacts…';

  @override
  String get contactsPickerHint =>
      'Uses the system contact picker — only the contact you select is shared with the app.';

  @override
  String get callerName => 'Caller name';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'Tap to type the caller name';

  @override
  String get enterName => 'Enter a name';

  @override
  String get enterValue => 'Enter a value';

  @override
  String get callerNumber => 'Caller number';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get scheduleDateTime => 'Schedule date & time';

  @override
  String get backgroundColor => 'Background color';

  @override
  String get dualSimLook => 'Dual SIM look';

  @override
  String get dualSimSubtitle => 'Shows a cosmetic SIM badge on the call screen';

  @override
  String get nightMode => 'Night mode';

  @override
  String get nightModeSubtitle => 'Darker styling on the fake call screen';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get pickFutureTime => 'Pick a schedule time in the future.';

  @override
  String scheduledFakeCallFrom(String name) {
    return 'Scheduled fake call from $name';
  }

  @override
  String updatedAndRescheduled(String name) {
    return 'Updated and rescheduled $name';
  }

  @override
  String savedButSchedulingFailed(String message) {
    return 'Saved profile, but scheduling failed: $message';
  }

  @override
  String couldNotOpenContacts(String error) {
    return 'Could not open contacts: $error';
  }

  @override
  String get ringtone => 'Ringtone';

  @override
  String get ringtoneHint => 'Bundled tones, or pick one from this device.';

  @override
  String get bundled => 'Bundled';

  @override
  String get fromDevice => 'From device';

  @override
  String get preview => 'Preview';

  @override
  String get chooseDeviceRingtone => 'Choose device ringtone';

  @override
  String get ringtoneEscapeDefault => 'Escape Default';

  @override
  String get ringtoneClassicPulse => 'Classic Pulse';

  @override
  String get ringtoneSoftChime => 'Soft Chime';

  @override
  String get ringtoneMessenger => 'Messenger';

  @override
  String get ringtoneCustom => 'Custom ringtone';

  @override
  String get customVoice => 'Custom voice';

  @override
  String get customVoiceHint =>
      'Optional clip played after the fake call is answered.';

  @override
  String recording(String time) {
    return 'Recording  $time';
  }

  @override
  String get voiceClipReady => 'Voice clip ready';

  @override
  String get noCustomVoiceYet => 'No custom voice yet';

  @override
  String get removeRecording => 'Remove recording';

  @override
  String get stop => 'Stop';

  @override
  String get recordCustomVoice => 'Record custom voice';

  @override
  String get micAccessTitle => 'Microphone access';

  @override
  String get micAccessBody =>
      'Escape Call needs the microphone so you can record a short custom voice clip that plays when you answer the fake call.\n\nAudio stays on this device — nothing is uploaded.';

  @override
  String get continueAction => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String get micBlockedTitle => 'Microphone blocked';

  @override
  String get micBlockedBody =>
      'Microphone permission is turned off for Escape Call. You can enable it in system settings to record a custom voice.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get micPermissionRequired =>
      'Microphone permission is required to record.';

  @override
  String get recordingEmpty => 'Recording was empty — try again.';

  @override
  String couldNotStartRecording(String error) {
    return 'Could not start recording: $error';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkModeSubtitle => 'Use the dark theme across the app';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'App language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get defaultRingtone => 'Default ringtone';

  @override
  String get defaultRingtoneHint => 'Used when creating a new fake call.';

  @override
  String get about => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get opensInBrowser => 'Opens in your browser';

  @override
  String get aboutPrivacyBlurb =>
      'Escape Call stores everything on this device. There is no account, login, or cloud sync.';

  @override
  String get couldNotOpenPrivacyLink => 'Could not open privacy policy link.';

  @override
  String get callTypePhone => 'Phone call';

  @override
  String get callTypePhoneShort => 'Phone';

  @override
  String get callTypeWhatsApp => 'WhatsApp';

  @override
  String get callTypeMessenger => 'Messenger';

  @override
  String get incomingCall => 'Incoming call';

  @override
  String get whatsappVoiceCall => 'WhatsApp voice call';

  @override
  String get messengerVoiceCall => 'Messenger voice call';

  @override
  String get audioCallFromMessenger => 'Audio call from Messenger';

  @override
  String get onCall => 'On call';

  @override
  String get decline => 'Decline';

  @override
  String get answer => 'Answer';

  @override
  String get accept => 'Accept';

  @override
  String get end => 'End';

  @override
  String get speaker => 'Speaker';

  @override
  String get mute => 'Mute';

  @override
  String get video => 'Video';

  @override
  String get swipeUpToAccept => 'Swipe up to accept';

  @override
  String get slideToAnswer => 'Slide to answer';

  @override
  String get mobile => 'Mobile';

  @override
  String get sim1 => 'SIM 1';

  @override
  String get unknownCaller => 'Unknown';

  @override
  String get allowNotificationsTitle => 'Allow notifications';

  @override
  String get allowNotificationsBody =>
      'Escape Call needs notification permission so your scheduled fake call can alert you at the right time — including when the app is in the background.';

  @override
  String get allow => 'Allow';

  @override
  String get allowExactAlarmsTitle => 'Allow exact alarms';

  @override
  String get allowExactAlarmsBody =>
      'On Android 12 and newer, Escape Call needs the \"Alarms & reminders\" permission so the fake call fires at the precise time you chose — even if the phone is in Doze / battery saver.\n\nYou will be taken to system settings to turn this on for Escape Call.';

  @override
  String get allowFullScreenTitle => 'Allow full-screen calls';

  @override
  String get allowFullScreenBody =>
      'To open the fake call over the lock screen like a real phone call, Android needs the full-screen intent permission (required on Android 14+).\n\nYou will be taken to system settings to allow this for Escape Call.';

  @override
  String get permissionStillRequiredTitle => 'Permission still required';

  @override
  String permissionStillRequiredBody(String labels) {
    return 'These permissions are still off, so the fake call cannot be scheduled reliably:\n\n• $labels';
  }

  @override
  String get ok => 'OK';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permExactAlarms => 'Alarms & reminders (exact alarms)';

  @override
  String get permFullScreen => 'Full-screen notifications';

  @override
  String get requiredPermissionsNotGranted =>
      'Required permissions were not granted.';

  @override
  String get unableToScheduleInactive =>
      'Unable to schedule — screen is no longer active.';

  @override
  String get exactAlarmsNotAllowed =>
      'Exact alarms are not allowed. Enable Alarms & reminders in settings.';

  @override
  String get notificationsDisabled =>
      'Notifications are disabled for this app.';

  @override
  String get fullScreenRequired =>
      'Full-screen intent permission is required for lock-screen calls.';

  @override
  String get failedToSchedule => 'Failed to schedule fake call.';

  @override
  String get unableToRescheduleInactive =>
      'Unable to reschedule — screen is no longer active.';
}
