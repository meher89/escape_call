import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/result.dart';
import '../../data/models/fake_call_profile.dart';
import '../../data/repositories/fake_call_repository.dart';
import '../../services/scheduling_service.dart';
import '../contacts_picker/contacts_picker_service.dart';
import '../settings/app_settings.dart';
import 'ringtone_option.dart';
import 'ringtone_picker_section.dart';
import 'voice_recording_section.dart';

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
      _ringtonePath = existing.ringtonePath?.isNotEmpty == true
          ? existing.ringtonePath!
          : ref.read(appSettingsProvider).defaultRingtonePath;
      _scheduledTime = existing.scheduledTime;
      _backgroundColor = Color(existing.backgroundColor);
      _isDualSim = existing.isDualSim;
      _isNightMode = existing.isNightMode;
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
        SnackBar(content: Text('Could not open contacts: $e')),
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
        const SnackBar(
          content: Text('Pick a schedule time in the future.'),
        ),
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
      callerNumber: _numberController.text.trim(),
      photoPath: _photoPath,
      ringtonePath: _ringtonePath,
      voiceRecordingPath: _voiceRecordingPath,
      scheduledTime: when,
      backgroundColor: _backgroundColor.toARGB32(),
      isDualSim: _isDualSim,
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

    switch (scheduled) {
      case Success():
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Updated and rescheduled ${profile.callerName}'
                  : 'Scheduled fake call from ${profile.callerName}',
            ),
          ),
        );
        navigator.pop(profile);
      case Failure(:final message):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Saved profile, but scheduling failed: $message',
            ),
          ),
        );
        // Profile is persisted; user can reopen to retry scheduling.
        navigator.pop(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit fake call' : 'New fake call'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: _CallerPhotoEditor(
                photoPath: _photoPath,
                onPickGallery: _pickPhotoFromGallery,
                onClear: () => setState(() => _photoPath = null),
              ),
            ),
            const SizedBox(height: 20),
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
                    ? 'Opening contacts…'
                    : 'Choose caller from contacts',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Uses the system contact picker — only the contact you select '
              'is shared with the app.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Caller name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _numberController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Caller number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a number' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Schedule date & time'),
              subtitle: Text(_formatSchedule(_scheduledTime)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickSchedule,
            ),
            const Divider(height: 32),
            RingtonePickerSection(
              selectedPath: _ringtonePath,
              onChanged: (path) => setState(() => _ringtonePath = path),
            ),
            const Divider(height: 32),
            VoiceRecordingSection(
              recordingPath: _voiceRecordingPath,
              onChanged: (path) => setState(() => _voiceRecordingPath = path),
            ),
            const Divider(height: 32),
            Text('Background color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final color in _presetColors)
                  _ColorDot(
                    color: color,
                    selected: _backgroundColor.toARGB32() == color.toARGB32(),
                    onTap: () => setState(() => _backgroundColor = color),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dual SIM look'),
              subtitle: const Text('Shows a cosmetic SIM badge on the call screen'),
              value: _isDualSim,
              onChanged: (v) => setState(() => _isDualSim = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Night mode'),
              subtitle: const Text('Darker styling on the fake call screen'),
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

const _presetColors = <Color>[
  Color(0xFF1B4332),
  Color(0xFF1D3557),
  Color(0xFF4A1942),
  Color(0xFF3D2C2E),
  Color(0xFF0F4C5C),
  Color(0xFF2B2D42),
  Color(0xFF22223B),
  Color(0xFF1A1A2E),
];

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
                  tooltip: 'Remove photo',
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onPickGallery,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(hasPhoto ? 'Change photo' : 'Add photo'),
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
