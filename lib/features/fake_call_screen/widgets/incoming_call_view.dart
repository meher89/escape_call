import 'package:flutter/material.dart';

import '../../../data/models/call_type.dart';
import '../../../l10n/l10n.dart';
import '../../../data/models/fake_call_profile.dart';
import 'call_action_button.dart';
import 'caller_avatar.dart';
import 'messenger_call_views.dart';
import 'whatsapp_call_views.dart';

class IncomingCallView extends StatelessWidget {
  const IncomingCallView({
    super.key,
    required this.profile,
    required this.onAnswer,
    required this.onDecline,
  });

  final FakeCallProfile profile;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return switch (profile.callType) {
      CallType.whatsapp => WhatsAppIncomingView(
          profile: profile,
          onAnswer: onAnswer,
          onDecline: onDecline,
        ),
      CallType.messenger => MessengerIncomingView(
          profile: profile,
          onAnswer: onAnswer,
          onDecline: onDecline,
        ),
      CallType.phone => _PhoneIncomingView(
          profile: profile,
          onAnswer: onAnswer,
          onDecline: onDecline,
        ),
    };
  }
}

class _PhoneIncomingView extends StatelessWidget {
  const _PhoneIncomingView({
    required this.profile,
    required this.onAnswer,
    required this.onDecline,
  });

  final FakeCallProfile profile;
  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textColor = Colors.white.withValues(
      alpha: profile.isNightMode ? 0.92 : 1,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 36),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              profile.callType.incomingLabel(l10n),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.72),
                fontSize: 15,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (profile.isDualSim) ...[
              const SizedBox(height: 10),
              _SimBadge(label: l10n.sim1),
            ],
            const Spacer(flex: 2),
            CallerAvatar(
              name: profile.callerName,
              photoPath: profile.photoPath,
              pulse: true,
            ),
            const SizedBox(height: 28),
            Text(
              profile.callerName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 32,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              profile.callerNumber.isEmpty ? l10n.mobile : profile.callerNumber,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 17,
              ),
            ),
            const Spacer(flex: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CallActionButton(
                  color: const Color(0xFFE74C3C),
                  icon: Icons.call_end_rounded,
                  label: l10n.decline,
                  onPressed: onDecline,
                ),
                CallActionButton(
                  color: const Color(0xFF2ECC71),
                  icon: Icons.call_rounded,
                  label: l10n.answer,
                  onPressed: onAnswer,
                ),
              ],
            ),
            const SizedBox(height: 28),
            SlideToAnswer(onAnswer: onAnswer),
          ],
        ),
      ),
    );
  }
}

class _SimBadge extends StatelessWidget {
  const _SimBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sim_card_outlined,
            size: 14,
            color: Colors.white.withValues(alpha: 0.85),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
