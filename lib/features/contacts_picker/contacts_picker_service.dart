import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'picked_contact.dart';

/// Picks **one** contact via the OS UI — never requests READ_CONTACTS.
///
/// Android: [Intent.ACTION_PICK] with `Phone.CONTENT_TYPE` (MethodChannel).
/// iOS: [FlutterNativeContactPicker] / CNContactPickerViewController.
class ContactsPickerService {
  ContactsPickerService({
    FlutterNativeContactPicker? plugin,
    MethodChannel? androidChannel,
  })  : _plugin = plugin ?? FlutterNativeContactPicker(),
        _androidChannel = androidChannel ??
            const MethodChannel('com.escapecall.escape_call/contacts');

  final FlutterNativeContactPicker _plugin;
  final MethodChannel _androidChannel;

  /// Opens the system contact picker. Returns null if the user cancels.
  Future<PickedContact?> pickContact() async {
    if (kIsWeb) return null;

    if (Platform.isAndroid) {
      return _pickAndroid();
    }
    return _pickViaPlugin();
  }

  Future<PickedContact?> _pickAndroid() async {
    try {
      final raw = await _androidChannel.invokeMethod<dynamic>('pickContact');
      if (raw == null) return null;
      if (raw is! Map) return null;

      final map = Map<String, dynamic>.from(raw);
      final name = (map['fullName'] as String?)?.trim() ?? '';
      final number = (map['phoneNumber'] as String?)?.trim() ?? '';
      if (name.isEmpty && number.isEmpty) return null;

      final photoPath = map['photoPath'] as String?;
      return PickedContact(
        fullName: name.isEmpty ? 'Unknown' : name,
        phoneNumber: number,
        photoPath: photoPath,
      );
    } on MissingPluginException {
      return _pickViaPlugin();
    } on PlatformException {
      return _pickViaPlugin();
    }
  }

  Future<PickedContact?> _pickViaPlugin() async {
    // Prefer phone-number mode so Android's ACTION_PICK returns a number row.
    final contact = await _plugin.selectPhoneNumber() ??
        await _plugin.selectContact();
    if (contact == null) return null;

    final number = contact.selectedPhoneNumber?.trim().isNotEmpty == true
        ? contact.selectedPhoneNumber!.trim()
        : (contact.phoneNumbers?.isNotEmpty == true
            ? contact.phoneNumbers!.first.trim()
            : '');
    final name = contact.fullName?.trim() ?? '';
    if (name.isEmpty && number.isEmpty) return null;

    return PickedContact(
      fullName: name.isEmpty ? 'Unknown' : name,
      phoneNumber: number,
    );
  }
}

final contactsPickerServiceProvider = Provider<ContactsPickerService>((ref) {
  return ContactsPickerService();
});
