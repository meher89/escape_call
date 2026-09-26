import 'dart:io';

import 'package:flutter/material.dart';

class CallerAvatar extends StatelessWidget {
  const CallerAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.size = 148,
    this.pulse = false,
  });

  final String name;
  final String? photoPath;
  final double size;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final avatar = _AvatarFace(
      name: name,
      photoPath: photoPath,
      size: size,
    );

    if (!pulse) return avatar;

    return _PulseRing(size: size + 28, child: avatar);
  }
}

class _AvatarFace extends StatelessWidget {
  const _AvatarFace({
    required this.name,
    required this.size,
    this.photoPath,
  });

  final String name;
  final String? photoPath;
  final double size;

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
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipOval(
        child: hasPhoto
            ? Image.file(
                File(photoPath!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _Initials(name: name),
              )
            : _Initials(name: name),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = _initialsFor(name);
    return ColoredBox(
      color: const Color(0xFF2D6A4F),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  String _initialsFor(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return ('${parts.first.characters.first}${parts.last.characters.first}')
        .toUpperCase();
  }
}

class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final delay in const [0.0, 0.35])
                Opacity(
                  opacity: (1 - ((t + delay) % 1.0)).clamp(0.0, 0.55),
                  child: Transform.scale(
                    scale: 0.82 + (((t + delay) % 1.0) * 0.28),
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              child!,
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}
