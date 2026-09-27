import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/result.dart';
import '../../data/models/call_type.dart';
import '../../l10n/l10n.dart';
import '../../data/models/fake_call_profile.dart';
import '../../data/repositories/fake_call_repository.dart';
import '../../services/scheduling_service.dart';
import '../contacts_picker/contacts_picker_service.dart';
import '../settings/app_settings.dart';
import 'ringtone_option.dart';
import 'ringtone_picker_section.dart';
import 'voice_recording_section.dart';
import 'widgets/call_type_logos.dart';

/// Form to create / edit a fake call and schedule its notification.
class CallSetupScreen extends ConsumerStatefulWidget {
  const CallSetupScreen({super.key, this.profileId});

  static const String routeName = '/call-setup';

  final String? profileId;

  @override
  ConsumerState<CallSetupScreen> createState() => _CallSetupScreenState();
}

class _CallSetupScreenState extends ConsumerState<CallSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();

  String? _photoPath;
  String? _voiceRecordingPath;
  late String _ringtonePath;
  DateTime _scheduledTime = DateTime.now().add(const Duration(minutes: 1));
  Color _backgroundColor = const Color(0xFF1B4332);
  CallType _callType = CallType.phone;
  bool _isDualSim = false;
  bool _isNightMode = false;
  bool _saving = false;
  bool _pickingContact = false;

  bool get _isEditing => widget.profileId != null;

  @override
  void initState() {
    super.initState();
    _ringtonePath = RingtoneOption.bundled.first.path;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  void _loadInitial() {
    final id = widget.profileId;
    if (id == null) {
      // New call: seed ringtone from app settings default.
      final defaultPath = ref.read(appSettingsProvider).defaultRingtonePath;
      setState(() => _ringtonePath = defaultPath);
      return;
    }

    final existing = ref.read(fakeCallRepositoryProvider).getProfileById(id);
    if (existing == null) return;

    _nameController.text = existing.callerName;
    _numberController.text = existing.callerNumber;
    setState(() {
      _photoPath = existing.photoPath;
      _voiceRecordingPath = existing.voiceRecordingPath;
      _ringtonePath = existing.callType.fixedRingtonePath ??
          (existing.ringtonePath?.isNotEmpty == true
              ? existing.ringtonePath!
              : ref.read(appSettingsProvider).defaultRingtonePath);
      _scheduledTime = existing.scheduledTime;
      _backgroundColor = Color(existing.backgroundColor);
      _callType = existing.callType;
      _isDualSim = existing.isDualSim;
      _isNightMode = existing.isNightMode;
    });
  }

  void _selectCallType(CallType type) {
    setState(() {
      _callType = type;
      _backgroundColor = Color(type.defaultBackgroundArgb);
      if (!type.showsDualSim) _isDualSim = false;
      final fixed = type.fixedRingtonePath;
      if (fixed != null) {
        _ringtonePath = fixed;
        _numberController.clear();
      } else if (_ringtonePath == CallType.messenger.fixedRingtonePath) {
        _ringtonePath = ref.read(appSettingsProvider).defaultRingtonePath;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _pickFromContacts() async {
    if (_pickingContact) return;
    setState(() => _pickingContact = true);
    try {
      final picked =
          await ref.read(contactsPickerServiceProvider).pickContact();
      if (!mounted || picked == null) return;

      setState(() {
        _nameController.text = picked.fullName;
        _numberController.text = picked.phoneNumber;
        if (picked.hasPhoto) {
          _photoPath = picked.photoPath;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotOpenContacts('$e'))),
      );
    } finally {
      if (mounted) setState(() => _pickingContact = false);
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _photoPath = file.path);
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledTime.isBefore(now) ? now : _scheduledTime,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledTime),
    );
    if (time == null || !mounted) return;

    setState(() {
      _scheduledTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final when = _scheduledTime;
    if (!when.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pickFutureTime)),
      );
      return;
    }

    setState(() => _saving = true);

    final repo = ref.read(fakeCallRepositoryProvider);
    final scheduling = ref.read(schedulingServiceProvider);
    final id = widget.profileId ?? const Uuid().v4();

    final profile = FakeCallProfile(
      id: id,
      callerName: _nameController.text.trim(),
      callerNumber: _callType.showsIdentityField
          ? _numberController.text.trim()
          : '',
      photoPath: _photoPath,
      ringtonePath: _callType.fixedRingtonePath ?? _ringtonePath,
      voiceRecordingPath: _voiceRecordingPath,
      scheduledTime: when,
      backgroundColor: _backgroundColor.toARGB32(),
      callType: _callType,
      isDualSim: _callType.showsDualSim ? _isDualSim : false,
      isNightMode: _isNightMode,
    );

    await repo.saveProfile(profile);

    if (!mounted) return;

    final scheduleFn =
        _isEditing ? scheduling.rescheduleProfile : scheduling.scheduleCall;
    final Result<void> scheduled = await scheduleFn(context, profile: profile);

    if (!mounted) return;
    setState(() => _saving = false);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;

    switch (scheduled) {
      case Success():
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? l10n.updatedAndRescheduled(profile.callerName)
                  : l10n.scheduledFakeCallFrom(profile.callerName),
            ),
          ),
        );
        navigator.pop(profile);
      case Failure(:final message):
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.savedButSchedulingFailed(message)),
          ),
        );
        // Profile is persisted; user can reopen to retry scheduling.
        navigator.pop(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editFakeCall : l10n.newFakeCall),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(l10n.callType, style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            _CallTypePicker(
              selected: _callType,
              onChanged: _selectCallType,
            ),
            const SizedBox(height: 24),
            Center(
              child: _CallerPhotoEditor(
                photoPath: _photoPath,
                onPickGallery: _pickPhotoFromGallery,
                onClear: () => setState(() => _photoPath = null),
              ),
            ),
            const SizedBox(height: 20),
            if (_callType.showsContactsPicker) ...[
              FilledButton.tonalIcon(
                onPressed: _pickingContact ? null : _pickFromContacts,
                icon: _pickingContact
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.contacts_outlined),
                label: Text(
                  _pickingContact
                      ? l10n.openingContacts
                      : l10n.chooseCallerFromContacts,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.contactsPickerHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
            ],
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: _callType == CallType.messenger
                    ? l10n.name
                    : l10n.callerName,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person_outline),
                hintText: _callType == CallType.messenger
                    ? l10n.nameHint
                    : null,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.enterName : null,
            ),
            if (_callType.showsIdentityField) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: _callType.identityFieldLabel(l10n),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.enterValue : null,
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(l10n.scheduleDateTime),
              subtitle: Text(_formatSchedule(_scheduledTime)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickSchedule,
            ),
            if (_callType.showsRingtonePicker) ...[
              const Divider(height: 32),
              RingtonePickerSection(
                selectedPath: _ringtonePath,
                onChanged: (path) => setState(() => _ringtonePath = path),
              ),
            ],
            const Divider(height: 32),
            VoiceRecordingSection(
              recordingPath: _voiceRecordingPath,
              onChanged: (path) => setState(() => _voiceRecordingPath = path),
            ),
            if (_callType.showsBackgroundPicker) ...[
              const Divider(height: 32),
              Text(l10n.backgroundColor, style: theme.textTheme.titleSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in _backgroundPresetsFor(_callType))
                    _ColorDot(
                      color: color,
                      selected:
                          _backgroundColor.toARGB32() == color.toARGB32(),
                      onTap: () => setState(() => _backgroundColor = color),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (_callType.showsDualSim)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.dualSimLook),
                subtitle: Text(l10n.dualSimSubtitle),
                value: _isDualSim,
                onChanged: (v) => setState(() => _isDualSim = v),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.nightMode),
              subtitle: Text(l10n.nightModeSubtitle),
              value: _isNightMode,
              onChanged: (v) => setState(() => _isNightMode = v),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSchedule(DateTime dt) {
    final local = MaterialLocalizations.of(context);
    return '${local.formatMediumDate(dt)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(dt))}';
  }
}

const _phonePresetColors = <Color>[
  Color(0xFF1B4332),
  Color(0xFF1D3557),
  Color(0xFF4A1942),
  Color(0xFF3D2C2E),
  Color(0xFF0F4C5C),
  Color(0xFF2B2D42),
  Color(0xFF22223B),
  Color(0xFF1A1A2E),
];

const _messengerPresetColors = <Color>[
  Color(0xFF960E0A), // classic Messenger red
  Color(0xFF7A0B08),
  Color(0xFF5C0A2A),
  Color(0xFF1D3557),
  Color(0xFF0E1621),
  Color(0xFF1B4332),
  Color(0xFF2B2D42),
  Color(0xFF4A1942),
  Color(0xFF0F4C5C),
  Color(0xFF22223B),
];

List<Color> _backgroundPresetsFor(CallType type) {
  return type == CallType.messenger
      ? _messengerPresetColors
      : _phonePresetColors;
}

class _CallTypePicker extends StatelessWidget {
  const _CallTypePicker({
    required this.selected,
    required this.onChanged,
  });

  final CallType selected;
  final ValueChanged<CallType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final type in CallType.values) ...[
          if (type != CallType.values.first) const SizedBox(height: 8),
          Material(
            color: selected == type
                ? type.accentColor.withValues(alpha: 0.14)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(type),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CallTypeLogo(type: type, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type.label(l10n),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.incomingLabel(l10n),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected == type
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: selected == type
                          ? type.accentColor
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CallerPhotoEditor extends StatelessWidget {
  const _CallerPhotoEditor({
    required this.photoPath,
    required this.onPickGallery,
    required this.onClear,
  });

  final String? photoPath;
  final VoidCallback onPickGallery;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasPhoto = photoPath != null &&
        photoPath!.isNotEmpty &&
        File(photoPath!).existsSync();

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 56,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              backgroundImage: hasPhoto ? FileImage(File(photoPath!)) : null,
              child: hasPhoto
                  ? null
                  : Icon(
                      Icons.person,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
            ),
            if (hasPhoto)
              Positioned(
                right: -4,
                top: -4,
                child: IconButton.filledTonal(
                  onPressed: onClear,
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: l10n.removePhoto,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onPickGallery,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(hasPhoto ? l10n.changePhoto : l10n.addPhoto),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.white24,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}
