import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// How the fake call is presented (phone vs chat-app voice call skins).
enum CallType {
  phone,
  whatsapp,
  messenger;

  String label(AppLocalizations l10n) => switch (this) {
        CallType.phone => l10n.callTypePhone,
        CallType.whatsapp => l10n.callTypeWhatsApp,
        CallType.messenger => l10n.callTypeMessenger,
      };

  String shortLabel(AppLocalizations l10n) => switch (this) {
        CallType.phone => l10n.callTypePhoneShort,
        CallType.whatsapp => l10n.callTypeWhatsApp,
        CallType.messenger => l10n.callTypeMessenger,
      };

  /// Status / notification line while ringing.
  String incomingLabel(AppLocalizations l10n) => switch (this) {
        CallType.phone => l10n.incomingCall,
        CallType.whatsapp => l10n.whatsappVoiceCall,
        CallType.messenger => l10n.messengerVoiceCall,
      };

  String inCallLabel(AppLocalizations l10n) => switch (this) {
        CallType.phone => l10n.onCall,
        CallType.whatsapp => l10n.whatsappVoiceCall,
        CallType.messenger => l10n.messengerVoiceCall,
      };

  /// Form field label for the second identity line.
  String identityFieldLabel(AppLocalizations l10n) => switch (this) {
        CallType.phone => l10n.callerNumber,
        CallType.whatsapp => l10n.phoneNumber,
        CallType.messenger => l10n.callerName,
      };

  IconData get icon => switch (this) {
        CallType.phone => Icons.call_rounded,
        CallType.whatsapp => Icons.chat_rounded,
        CallType.messenger => Icons.forum_rounded,
      };

  /// Brand-adjacent accent (not official logos).
  Color get accentColor => switch (this) {
        CallType.phone => const Color(0xFF2ECC71),
        CallType.whatsapp => const Color(0xFF25D366),
        CallType.messenger => const Color(0xFF0084FF),
      };

  /// Default call-screen background when this type is selected.
  int get defaultBackgroundArgb => switch (this) {
        CallType.phone => 0xFF1B4332,
        CallType.whatsapp => 0xFF075E54,
        CallType.messenger => 0xFF960E0A,
      };

  bool get showsDualSim => this == CallType.phone;

  bool get showsBackgroundPicker =>
      this == CallType.phone || this == CallType.messenger;

  bool get showsContactsPicker => this != CallType.messenger;

  bool get showsRingtonePicker => this != CallType.messenger;

  bool get showsIdentityField => this != CallType.messenger;

  /// Fixed ringtone used for Messenger (user cannot change it).
  String? get fixedRingtonePath => switch (this) {
        CallType.messenger => 'asset:audio/facebook_call.mp3',
        _ => null,
      };

  String get storageValue => name;

  /// English labels for system notifications (no BuildContext available).
  String get notificationIncomingLabel => switch (this) {
        CallType.phone => 'Incoming call',
        CallType.whatsapp => 'WhatsApp voice call',
        CallType.messenger => 'Messenger voice call',
      };

  String get notificationShortLabel => switch (this) {
        CallType.phone => 'Phone',
        CallType.whatsapp => 'WhatsApp',
        CallType.messenger => 'Messenger',
      };

  static CallType fromStorage(String? value) {
    if (value == null || value.isEmpty) return CallType.phone;
    return CallType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => CallType.phone,
    );
  }
}
