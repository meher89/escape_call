/// Single contact returned from the native picker (ACTION_PICK / CNContactPicker).
class PickedContact {
  const PickedContact({
    required this.fullName,
    required this.phoneNumber,
    this.photoPath,
  });

  final String fullName;
  final String phoneNumber;

  /// App-private file path when a contact thumbnail could be copied; otherwise null.
  final String? photoPath;

  bool get hasPhoto => photoPath != null && photoPath!.isNotEmpty;
}
