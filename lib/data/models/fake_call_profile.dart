import 'call_type.dart';

/// A scheduled fake-call profile persisted as JSON on device.
class FakeCallProfile {
  FakeCallProfile({
    required this.id,
    required this.callerName,
    required this.callerNumber,
    this.photoPath,
    this.ringtonePath,
    this.voiceRecordingPath,
    required this.scheduledTime,
    required this.backgroundColor,
    this.callType = CallType.phone,
    this.isDualSim = false,
    this.isNightMode = false,
  });

  final String id;
  String callerName;
  String callerNumber;
  String? photoPath;
  String? ringtonePath;
  String? voiceRecordingPath;
  DateTime scheduledTime;

  /// ARGB color value (e.g. `0xFF1B4332`).
  int backgroundColor;
  CallType callType;
  bool isDualSim;
  bool isNightMode;

  FakeCallProfile copyWith({
    String? id,
    String? callerName,
    String? callerNumber,
    String? photoPath,
    String? ringtonePath,
    String? voiceRecordingPath,
    DateTime? scheduledTime,
    int? backgroundColor,
    CallType? callType,
    bool? isDualSim,
    bool? isNightMode,
    bool clearPhotoPath = false,
    bool clearRingtonePath = false,
    bool clearVoiceRecordingPath = false,
  }) {
    return FakeCallProfile(
      id: id ?? this.id,
      callerName: callerName ?? this.callerName,
      callerNumber: callerNumber ?? this.callerNumber,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      ringtonePath:
          clearRingtonePath ? null : (ringtonePath ?? this.ringtonePath),
      voiceRecordingPath: clearVoiceRecordingPath
          ? null
          : (voiceRecordingPath ?? this.voiceRecordingPath),
      scheduledTime: scheduledTime ?? this.scheduledTime,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      callType: callType ?? this.callType,
      isDualSim: isDualSim ?? this.isDualSim,
      isNightMode: isNightMode ?? this.isNightMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'callerName': callerName,
        'callerNumber': callerNumber,
        'photoPath': photoPath,
        'ringtonePath': ringtonePath,
        'voiceRecordingPath': voiceRecordingPath,
        'scheduledTime': scheduledTime.toIso8601String(),
        'backgroundColor': backgroundColor,
        'callType': callType.storageValue,
        'isDualSim': isDualSim,
        'isNightMode': isNightMode,
      };

  factory FakeCallProfile.fromJson(Map<String, dynamic> json) {
    return FakeCallProfile(
      id: json['id'] as String,
      callerName: json['callerName'] as String? ?? 'Unknown',
      callerNumber: json['callerNumber'] as String? ?? '',
      photoPath: json['photoPath'] as String?,
      ringtonePath: json['ringtonePath'] as String?,
      voiceRecordingPath: json['voiceRecordingPath'] as String?,
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      backgroundColor: (json['backgroundColor'] as num?)?.toInt() ?? 0xFF1B4332,
      callType: CallType.fromStorage(json['callType'] as String?),
      isDualSim: json['isDualSim'] as bool? ?? false,
      isNightMode: json['isNightMode'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'FakeCallProfile(id: $id, callType: $callType, '
        'callerName: $callerName, callerNumber: $callerNumber, '
        'scheduledTime: $scheduledTime)';
  }
}
