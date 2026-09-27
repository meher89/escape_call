// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Escape Call';

  @override
  String get settings => 'Paramètres';

  @override
  String get newCall => 'Nouvel appel';

  @override
  String get noUpcomingCalls => 'Aucun appel à venir';

  @override
  String get noUpcomingCallsHint =>
      'Planifiez un faux appel avec un contact, une sonnerie et une heure. Il apparaîtra ici jusqu’à ce qu’il sonne ou que vous l’annuliez.';

  @override
  String get upcomingScheduledCalls => 'Appels planifiés';

  @override
  String get cancelScheduledCallTitle => 'Annuler l’appel planifié ?';

  @override
  String cancelScheduledCallBody(String name) {
    return 'Cela supprime le faux appel de $name et annule sa notification.';
  }

  @override
  String get keep => 'Garder';

  @override
  String get cancelCall => 'Annuler l’appel';

  @override
  String cancelledCallFrom(String name) {
    return 'Appel de $name annulé';
  }

  @override
  String get edit => 'Modifier';

  @override
  String get cancel => 'Annuler';

  @override
  String get previewNow => 'Aperçu maintenant';

  @override
  String get newFakeCall => 'Nouveau faux appel';

  @override
  String get editFakeCall => 'Modifier le faux appel';

  @override
  String get save => 'Enregistrer';

  @override
  String get callType => 'Type d’appel';

  @override
  String get chooseCallerFromContacts => 'Choisir un contact';

  @override
  String get openingContacts => 'Ouverture des contacts…';

  @override
  String get contactsPickerHint =>
      'Utilise le sélecteur de contacts système — seul le contact choisi est partagé avec l’application.';

  @override
  String get callerName => 'Nom de l’appelant';

  @override
  String get name => 'Nom';

  @override
  String get nameHint => 'Appuyez pour saisir le nom';

  @override
  String get enterName => 'Saisissez un nom';

  @override
  String get enterValue => 'Saisissez une valeur';

  @override
  String get callerNumber => 'Numéro de l’appelant';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get scheduleDateTime => 'Date et heure';

  @override
  String get backgroundColor => 'Couleur d’arrière-plan';

  @override
  String get dualSimLook => 'Apparence double SIM';

  @override
  String get dualSimSubtitle =>
      'Affiche un badge SIM cosmétique sur l’écran d’appel';

  @override
  String get nightMode => 'Mode nuit';

  @override
  String get nightModeSubtitle => 'Style plus sombre sur l’écran du faux appel';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get pickFutureTime => 'Choisissez une heure dans le futur.';

  @override
  String scheduledFakeCallFrom(String name) {
    return 'Faux appel de $name planifié';
  }

  @override
  String updatedAndRescheduled(String name) {
    return '$name mis à jour et replanifié';
  }

  @override
  String savedButSchedulingFailed(String message) {
    return 'Profil enregistré, mais la planification a échoué : $message';
  }

  @override
  String couldNotOpenContacts(String error) {
    return 'Impossible d’ouvrir les contacts : $error';
  }

  @override
  String get ringtone => 'Sonnerie';

  @override
  String get ringtoneHint =>
      'Sonneries intégrées, ou choisissez-en une sur cet appareil.';

  @override
  String get bundled => 'Intégrée';

  @override
  String get fromDevice => 'Depuis l’appareil';

  @override
  String get preview => 'Aperçu';

  @override
  String get chooseDeviceRingtone => 'Choisir une sonnerie de l’appareil';

  @override
  String get ringtoneEscapeDefault => 'Escape par défaut';

  @override
  String get ringtoneClassicPulse => 'Impulsion classique';

  @override
  String get ringtoneSoftChime => 'Carillon doux';

  @override
  String get ringtoneMessenger => 'Messenger';

  @override
  String get ringtoneCustom => 'Sonnerie personnalisée';

  @override
  String get customVoice => 'Voix personnalisée';

  @override
  String get customVoiceHint =>
      'Extrait optionnel lu après avoir répondu au faux appel.';

  @override
  String recording(String time) {
    return 'Enregistrement  $time';
  }

  @override
  String get voiceClipReady => 'Extrait vocal prêt';

  @override
  String get noCustomVoiceYet => 'Pas encore de voix personnalisée';

  @override
  String get removeRecording => 'Supprimer l’enregistrement';

  @override
  String get stop => 'Arrêter';

  @override
  String get recordCustomVoice => 'Enregistrer une voix';

  @override
  String get micAccessTitle => 'Accès au microphone';

  @override
  String get micAccessBody =>
      'Escape Call a besoin du microphone pour enregistrer un court extrait vocal lu lorsque vous répondez au faux appel.\n\nL’audio reste sur cet appareil — rien n’est envoyé.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get micBlockedTitle => 'Microphone bloqué';

  @override
  String get micBlockedBody =>
      'L’autorisation du microphone est désactivée pour Escape Call. Vous pouvez l’activer dans les paramètres système pour enregistrer une voix.';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get micPermissionRequired =>
      'L’autorisation du microphone est requise pour enregistrer.';

  @override
  String get recordingEmpty => 'L’enregistrement était vide — réessayez.';

  @override
  String couldNotStartRecording(String error) {
    return 'Impossible de démarrer l’enregistrement : $error';
  }

  @override
  String get appearance => 'Apparence';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get darkModeSubtitle =>
      'Utiliser le thème sombre dans toute l’application';

  @override
  String get language => 'Langue';

  @override
  String get languageSubtitle => 'Langue de l’application';

  @override
  String get languageSystem => 'Par défaut du système';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get defaultRingtone => 'Sonnerie par défaut';

  @override
  String get defaultRingtoneHint =>
      'Utilisée lors de la création d’un nouveau faux appel.';

  @override
  String get about => 'À propos';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get opensInBrowser => 'S’ouvre dans le navigateur';

  @override
  String get aboutPrivacyBlurb =>
      'Escape Call stocke tout sur cet appareil. Il n’y a ni compte, ni connexion, ni synchronisation cloud.';

  @override
  String get couldNotOpenPrivacyLink =>
      'Impossible d’ouvrir le lien de confidentialité.';

  @override
  String get callTypePhone => 'Appel téléphonique';

  @override
  String get callTypePhoneShort => 'Téléphone';

  @override
  String get callTypeWhatsApp => 'WhatsApp';

  @override
  String get callTypeMessenger => 'Messenger';

  @override
  String get incomingCall => 'Appel entrant';

  @override
  String get whatsappVoiceCall => 'Appel vocal WhatsApp';

  @override
  String get messengerVoiceCall => 'Appel vocal Messenger';

  @override
  String get audioCallFromMessenger => 'Appel audio depuis Messenger';

  @override
  String get onCall => 'En communication';

  @override
  String get decline => 'Refuser';

  @override
  String get answer => 'Répondre';

  @override
  String get accept => 'Accepter';

  @override
  String get end => 'Raccrocher';

  @override
  String get speaker => 'Haut-parleur';

  @override
  String get mute => 'Muet';

  @override
  String get video => 'Vidéo';

  @override
  String get swipeUpToAccept => 'Glisser vers le haut pour accepter';

  @override
  String get slideToAnswer => 'Glisser pour répondre';

  @override
  String get mobile => 'Mobile';

  @override
  String get sim1 => 'SIM 1';

  @override
  String get unknownCaller => 'Inconnu';

  @override
  String get allowNotificationsTitle => 'Autoriser les notifications';

  @override
  String get allowNotificationsBody =>
      'Escape Call a besoin de l’autorisation de notification pour vous alerter à l’heure prévue — y compris lorsque l’application est en arrière-plan.';

  @override
  String get allow => 'Autoriser';

  @override
  String get allowExactAlarmsTitle => 'Autoriser les alarmes exactes';

  @override
  String get allowExactAlarmsBody =>
      'Sur Android 12 et versions ultérieures, Escape Call a besoin de l’autorisation « Alarmes et rappels » pour que le faux appel sonne à l’heure précise — même en mode Doze / économie d’énergie.\n\nVous serez dirigé vers les paramètres système pour l’activer.';

  @override
  String get allowFullScreenTitle => 'Autoriser les appels plein écran';

  @override
  String get allowFullScreenBody =>
      'Pour ouvrir le faux appel sur l’écran de verrouillage comme un vrai appel, Android a besoin de l’autorisation d’intention plein écran (requise sur Android 14+).\n\nVous serez dirigé vers les paramètres système pour l’autoriser.';

  @override
  String get permissionStillRequiredTitle => 'Autorisation toujours requise';

  @override
  String permissionStillRequiredBody(String labels) {
    return 'Ces autorisations sont encore désactivées, le faux appel ne peut pas être planifié de façon fiable :\n\n• $labels';
  }

  @override
  String get ok => 'OK';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permExactAlarms => 'Alarmes et rappels (alarmes exactes)';

  @override
  String get permFullScreen => 'Notifications plein écran';

  @override
  String get requiredPermissionsNotGranted =>
      'Les autorisations requises n’ont pas été accordées.';

  @override
  String get unableToScheduleInactive =>
      'Impossible de planifier — l’écran n’est plus actif.';

  @override
  String get exactAlarmsNotAllowed =>
      'Les alarmes exactes ne sont pas autorisées. Activez Alarmes et rappels dans les paramètres.';

  @override
  String get notificationsDisabled =>
      'Les notifications sont désactivées pour cette application.';

  @override
  String get fullScreenRequired =>
      'L’autorisation d’intention plein écran est requise pour les appels sur l’écran de verrouillage.';

  @override
  String get failedToSchedule => 'Échec de la planification du faux appel.';

  @override
  String get unableToRescheduleInactive =>
      'Impossible de replanifier — l’écran n’est plus actif.';
}
