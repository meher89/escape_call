import 'package:flutter/material.dart';

import '../../../data/models/fake_call_profile.dart';
import 'call_action_button.dart';
import 'caller_avatar.dart';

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
              'Incoming call',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.72),
                fontSize: 15,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (profile.isDualSim) ...[
              const SizedBox(height: 10),
              const _SimBadge(label: 'SIM 1'),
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
              profile.callerNumber.isEmpty
                  ? 'Mobile'
                  : profile.callerNumber,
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
                  label: 'Decline',
                  onPressed: onDecline,
                ),
                CallActionButton(
                  color: const Color(0xFF2ECC71),
                  icon: Icons.call_rounded,
                  label: 'Answer',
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
