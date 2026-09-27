import 'package:flutter/material.dart';

import '../../../data/models/call_type.dart';

/// Brand mark for a [CallType] in pickers / lists.
class CallTypeLogo extends StatelessWidget {
  const CallTypeLogo({
    super.key,
    required this.type,
    this.size = 40,
  });

  final CallType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      CallType.phone => _PhoneLogo(size: size),
      CallType.whatsapp => WhatsAppLogo(size: size),
      CallType.messenger => MessengerLogo(size: size),
    };
  }
}

class _PhoneLogo extends StatelessWidget {
  const _PhoneLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: CallType.phone.accentColor,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        Icons.call_rounded,
        color: Colors.white,
        size: size * 0.55,
      ),
    );
  }
}

/// WhatsApp-style green bubble with phone (drawn mark, not an official asset).
class WhatsAppLogo extends StatelessWidget {
  const WhatsAppLogo({super.key, this.size = 40});

  final double size;

  static const green = Color(0xFF25D366);
  static const darkGreen = Color(0xFF128C7E);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size.square(size),
        painter: _WhatsAppLogoPainter(),
      ),
    );
  }
}

class _WhatsAppLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bubble = Path()
      ..moveTo(w * 0.50, h * 0.08)
      ..cubicTo(w * 0.22, h * 0.08, w * 0.08, h * 0.28, w * 0.08, h * 0.48)
      ..cubicTo(w * 0.08, h * 0.64, w * 0.18, h * 0.78, w * 0.34, h * 0.84)
      ..lineTo(w * 0.18, h * 0.96)
      ..lineTo(w * 0.42, h * 0.88)
      ..cubicTo(w * 0.45, h * 0.89, w * 0.48, h * 0.90, w * 0.50, h * 0.90)
      ..cubicTo(w * 0.78, h * 0.90, w * 0.92, h * 0.70, w * 0.92, h * 0.48)
      ..cubicTo(w * 0.92, h * 0.28, w * 0.78, h * 0.08, w * 0.50, h * 0.08)
      ..close();

    canvas.drawPath(
      bubble,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [WhatsAppLogo.green, WhatsAppLogo.darkGreen],
        ).createShader(Offset.zero & size),
    );

    // White phone handset
    final phone = Path()
      ..moveTo(w * 0.34, h * 0.38)
      ..cubicTo(w * 0.32, h * 0.34, w * 0.36, h * 0.30, w * 0.40, h * 0.32)
      ..lineTo(w * 0.46, h * 0.36)
      ..cubicTo(w * 0.48, h * 0.38, w * 0.48, h * 0.42, w * 0.46, h * 0.44)
      ..lineTo(w * 0.42, h * 0.48)
      ..cubicTo(w * 0.46, h * 0.56, w * 0.52, h * 0.62, w * 0.60, h * 0.66)
      ..lineTo(w * 0.64, h * 0.62)
      ..cubicTo(w * 0.66, h * 0.60, w * 0.70, h * 0.60, w * 0.72, h * 0.62)
      ..lineTo(w * 0.76, h * 0.68)
      ..cubicTo(w * 0.78, h * 0.72, w * 0.74, h * 0.76, w * 0.70, h * 0.74)
      ..cubicTo(w * 0.52, h * 0.68, w * 0.40, h * 0.56, w * 0.34, h * 0.38)
      ..close();

    canvas.drawPath(phone, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Messenger-style gradient bubble with lightning bolt.
class MessengerLogo extends StatelessWidget {
  const MessengerLogo({super.key, this.size = 40});

  final double size;

  static const blue = Color(0xFF0084FF);
  static const purple = Color(0xFFA033FF);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size.square(size),
        painter: _MessengerLogoPainter(),
      ),
    );
  }
}

class _MessengerLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bubble = Path()
      ..moveTo(w * 0.18, h * 0.12)
      ..cubicTo(w * 0.05, h * 0.22, w * 0.02, h * 0.42, w * 0.08, h * 0.58)
      ..cubicTo(w * 0.12, h * 0.68, w * 0.20, h * 0.74, w * 0.30, h * 0.76)
      ..lineTo(w * 0.22, h * 0.92)
      ..lineTo(w * 0.42, h * 0.78)
      ..cubicTo(w * 0.55, h * 0.82, w * 0.72, h * 0.78, w * 0.82, h * 0.66)
      ..cubicTo(w * 0.96, h * 0.48, w * 0.94, h * 0.22, w * 0.78, h * 0.12)
      ..cubicTo(w * 0.62, h * 0.02, w * 0.35, h * 0.02, w * 0.18, h * 0.12)
      ..close();

    canvas.drawPath(
      bubble,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MessengerLogo.blue, MessengerLogo.purple],
        ).createShader(Offset.zero & size),
    );

    final bolt = Path()
      ..moveTo(w * 0.58, h * 0.22)
      ..lineTo(w * 0.38, h * 0.48)
      ..lineTo(w * 0.48, h * 0.48)
      ..lineTo(w * 0.40, h * 0.72)
      ..lineTo(w * 0.62, h * 0.42)
      ..lineTo(w * 0.52, h * 0.42)
      ..close();

    canvas.drawPath(bolt, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
