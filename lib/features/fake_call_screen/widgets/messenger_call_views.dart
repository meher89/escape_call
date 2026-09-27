import 'dart:io';

import 'package:flutter/material.dart';

import '../../../data/models/fake_call_profile.dart';
import '../../../l10n/l10n.dart';
import '../fake_call_session.dart';

/// Messenger incoming audio call — matches the classic red Messenger call UI.
class MessengerIncomingView extends StatelessWidget {
  const MessengerIncomingView({
    super.key,
    required this.profile,
    required this.onAnswer,
    required this.onDecline,
  });

  final FakeCallProfile profile;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  /// Classic Messenger incoming-call defaults.
  static const declineRed = Color(0xFFE53935);
  static const answerGreen = Color(0xFF4CAF50);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const avatarSize = 120.0;
    final bg = Color(profile.backgroundColor);

    return ColoredBox(
      color: bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 48, 32, 48),
          child: Column(
            children: [
              const Spacer(flex: 1),
              _MessengerAvatar(
                name: profile.callerName,
                photoPath: profile.photoPath,
                size: avatarSize,
                fallbackColor: Color.lerp(bg, Colors.black, 0.25)!,
              ),
              const SizedBox(height: 20),
              Text(
                profile.callerName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.audioCallFromMessenger,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(flex: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    color: declineRed,
                    icon: Icons.close_rounded,
                    label: l10n.decline,
                    onPressed: onDecline,
                  ),
                  _CallButton(
                    color: answerGreen,
                    icon: Icons.call_rounded,
                    label: l10n.answer,
                    onPressed: onAnswer,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class MessengerInCallView extends StatelessWidget {
  const MessengerInCallView({
    super.key,
    required this.profile,
    required this.elapsed,
    required this.speakerOn,
    required this.onToggleSpeaker,
    required this.onHangUp,
  });

  final FakeCallProfile profile;
  final Duration elapsed;
  final bool speakerOn;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onHangUp;

  static const endRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final bg = Color(profile.backgroundColor);

    return ColoredBox(
      color: bg,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.close_fullscreen_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    tooltip: 'Minimize',
                  ),
                  Expanded(
                    child: Text(
                      profile.callerName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.person_add_alt_1_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
            _MessengerAvatar(
              name: profile.callerName,
              photoPath: profile.photoPath,
              size: 128,
              fallbackColor: Color.lerp(bg, Colors.black, 0.25)!,
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                profile.callerName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatCallDuration(elapsed),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFeatures: [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(flex: 4),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _MessengerControlButton(
                    onPressed: () {},
                    child: const Icon(
                      Icons.videocam_off_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  _MessengerControlButton(
                    onPressed: () {},
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  _MessengerControlButton(
                    onPressed: () {},
                    child: const _ActivitiesIcon(),
                  ),
                  _MessengerControlButton(
                    onPressed: onToggleSpeaker,
                    active: speakerOn,
                    activeForeground: bg,
                    child: Icon(
                      Icons.volume_up_rounded,
                      color: speakerOn ? bg : Colors.white,
                      size: 26,
                    ),
                  ),
                  _MessengerControlButton(
                    onPressed: onHangUp,
                    color: endRed,
                    child: const Icon(
                      Icons.call_end_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clapper + gamepad combo like Messenger’s “Watch / Play” control.
class _ActivitiesIcon extends StatelessWidget {
  const _ActivitiesIcon();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 28,
      height: 28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            top: 1,
            child: Icon(Icons.movie_creation_outlined, color: Colors.white, size: 16),
          ),
          Positioned(
            right: 0,
            bottom: 1,
            child: Icon(Icons.sports_esports_outlined, color: Colors.white, size: 16),
          ),
        ],
      ),
    );
  }
}

class _MessengerControlButton extends StatelessWidget {
  const _MessengerControlButton({
    required this.child,
    required this.onPressed,
    this.color,
    this.active = false,
    this.activeForeground,
  });

  final Widget child;
  final VoidCallback onPressed;
  final Color? color;
  final bool active;
  final Color? activeForeground;

  @override
  Widget build(BuildContext context) {
    final bg = color ??
        (active
            ? Colors.white
            : const Color(0xFF2A0A09).withValues(alpha: 0.55));

    return Material(
      color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _MessengerAvatar extends StatelessWidget {
  const _MessengerAvatar({
    required this.name,
    required this.size,
    this.photoPath,
    this.fallbackColor = const Color(0xFF6B0A08),
  });

  final String name;
  final String? photoPath;
  final double size;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoPath != null &&
        photoPath!.isNotEmpty &&
        File(photoPath!).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: hasPhoto
            ? Image.file(
                File(photoPath!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _Initials(name: name, color: fallbackColor),
              )
            : _Initials(name: name, color: fallbackColor),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    String initials = '?';
    if (parts.isNotEmpty && parts.first.isNotEmpty) {
      if (parts.length == 1) {
        initials = parts.first.characters.take(2).toString().toUpperCase();
      } else {
        initials =
            ('${parts.first.characters.first}${parts.last.characters.first}')
                .toUpperCase();
      }
    }

    return ColoredBox(
      color: color,
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          elevation: 2,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 70,
              height: 70,
              child: Icon(icon, color: Colors.white, size: 34),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
