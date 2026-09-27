import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/fake_call_profile.dart';
import '../../../l10n/l10n.dart';
import '../fake_call_session.dart';

/// WhatsApp-style incoming voice call (matches classic WA swipe-up accept UI).
class WhatsAppIncomingView extends StatefulWidget {
  const WhatsAppIncomingView({
    super.key,
    required this.profile,
    required this.onAnswer,
    required this.onDecline,
  });

  final FakeCallProfile profile;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  static const answerGreen = Color(0xFF25D366);
  static const declineRed = Color(0xFFE53935);

  @override
  State<WhatsAppIncomingView> createState() => _WhatsAppIncomingViewState();
}

class _WhatsAppIncomingViewState extends State<WhatsAppIncomingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chevronController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  double _swipeOffset = 0;
  static const _swipeThreshold = 72.0;

  @override
  void dispose() {
    _chevronController.dispose();
    super.dispose();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _swipeOffset = (_swipeOffset - details.delta.dy).clamp(0.0, 110.0);
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final flingUp = (details.primaryVelocity ?? 0) < -600;
    if (_swipeOffset >= _swipeThreshold || flingUp) {
      HapticFeedback.mediumImpact();
      widget.onAnswer();
      return;
    }
    setState(() => _swipeOffset = 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bg = Color(widget.profile.backgroundColor);
    final sideBtnBg = Color.lerp(bg, Colors.black, 0.35)!;

    return ColoredBox(
      color: bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
          child: Column(
            children: [
              const Spacer(flex: 1),
              _WaAvatar(
                name: widget.profile.callerName,
                photoPath: widget.profile.photoPath,
                size: 118,
                fallbackColor: Color.lerp(bg, Colors.black, 0.2)!,
              ),
              const SizedBox(height: 22),
              Text(
                widget.profile.callerName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.whatsappVoiceCall,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(flex: 3),
              SizedBox(
                height: 56,
                child: AnimatedBuilder(
                  animation: _chevronController,
                  builder: (context, _) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Opacity(
                            opacity: _chevronOpacity(i),
                            child: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: Colors.white.withValues(alpha: 0.55),
                              size: 22,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: _WaSideButton(
                        background: sideBtnBg,
                        onPressed: widget.onDecline,
                        child: const Icon(
                          Icons.call_end_rounded,
                          color: WhatsAppIncomingView.declineRed,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(0, -_swipeOffset),
                          child: GestureDetector(
                            onVerticalDragUpdate: _onVerticalDragUpdate,
                            onVerticalDragEnd: _onVerticalDragEnd,
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              widget.onAnswer();
                            },
                            child: Container(
                              width: 76,
                              height: 76,
                              decoration: const BoxDecoration(
                                color: WhatsAppIncomingView.answerGreen,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x66000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.call_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.swipeUpToAccept,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: _WaSideButton(
                        background: sideBtnBg,
                        onPressed: () {},
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  double _chevronOpacity(int index) {
    final t = (_chevronController.value + (3 - index) * 0.15) % 1.0;
    return (0.25 + 0.55 * (1 - (t - 0.5).abs() * 2)).clamp(0.2, 0.8);
  }
}

class _WaSideButton extends StatelessWidget {
  const _WaSideButton({
    required this.background,
    required this.child,
    required this.onPressed,
  });

  final Color background;
  final Widget child;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 58,
          height: 58,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _WaAvatar extends StatelessWidget {
  const _WaAvatar({
    required this.name,
    required this.size,
    this.photoPath,
    this.fallbackColor = const Color(0xFF054C44),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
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
                    _WaInitials(name: name, color: fallbackColor),
              )
            : _WaInitials(name: name, color: fallbackColor),
      ),
    );
  }
}

class _WaInitials extends StatelessWidget {
  const _WaInitials({required this.name, required this.color});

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
            fontSize: 40,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class WhatsAppInCallView extends StatelessWidget {
  const WhatsAppInCallView({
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

  static const _green = Color(0xFF25D366);
  static const _red = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bg = Color(profile.backgroundColor);

    return ColoredBox(
      color: bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                formatCallDuration(elapsed),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.whatsappVoiceCall,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 13,
                ),
              ),
              const Spacer(flex: 2),
              _WaAvatar(
                name: profile.callerName,
                photoPath: profile.photoPath,
                size: 120,
                fallbackColor: Color.lerp(bg, Colors.black, 0.2)!,
              ),
              const SizedBox(height: 24),
              Text(
                profile.callerName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _WaChip(
                    icon: Icons.volume_up_rounded,
                    label: l10n.speaker,
                    active: speakerOn,
                    onPressed: onToggleSpeaker,
                  ),
                  _WaChip(
                    icon: Icons.videocam_outlined,
                    label: l10n.video,
                    active: false,
                    onPressed: () {},
                    enabled: false,
                  ),
                  _WaChip(
                    icon: Icons.mic_off_rounded,
                    label: l10n.mute,
                    active: false,
                    onPressed: () {},
                    enabled: false,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Material(
                color: _red,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onHangUp,
                  child: const SizedBox(
                    width: 72,
                    height: 72,
                    child: Icon(
                      Icons.call_end_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.end,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaChip extends StatelessWidget {
  const _WaChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? WhatsAppInCallView._green
        : Colors.white.withValues(alpha: enabled ? 0.12 : 0.05);
    final fg = active
        ? Colors.white
        : Colors.white.withValues(alpha: enabled ? 0.9 : 0.35);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: bg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(icon, color: fg),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: enabled ? 0.75 : 0.35),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
