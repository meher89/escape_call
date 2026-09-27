import 'package:flutter/material.dart';

import '../../../data/models/call_type.dart';
import '../../../l10n/l10n.dart';
import '../../../data/models/fake_call_profile.dart';
import '../fake_call_session.dart';
import 'call_action_button.dart';
import 'caller_avatar.dart';
import 'messenger_call_views.dart';
import 'whatsapp_call_views.dart';

class InCallView extends StatelessWidget {
  const InCallView({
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

  @override
  Widget build(BuildContext context) {
    return switch (profile.callType) {
      CallType.whatsapp => WhatsAppInCallView(
          profile: profile,
          elapsed: elapsed,
          speakerOn: speakerOn,
          onToggleSpeaker: onToggleSpeaker,
          onHangUp: onHangUp,
        ),
      CallType.messenger => MessengerInCallView(
          profile: profile,
          elapsed: elapsed,
          speakerOn: speakerOn,
          onToggleSpeaker: onToggleSpeaker,
          onHangUp: onHangUp,
        ),
      CallType.phone => _PhoneInCallView(
          profile: profile,
          elapsed: elapsed,
          speakerOn: speakerOn,
          onToggleSpeaker: onToggleSpeaker,
          onHangUp: onHangUp,
        ),
    };
  }
}

class _PhoneInCallView extends StatelessWidget {
  const _PhoneInCallView({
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
              formatCallDuration(elapsed),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.75),
                fontSize: 16,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 1,
              ),
            ),
            if (profile.isDualSim) ...[
              const SizedBox(height: 10),
              Icon(
                Icons.sim_card_outlined,
                size: 16,
                color: textColor.withValues(alpha: 0.65),
              ),
            ],
            const Spacer(flex: 2),
            CallerAvatar(
              name: profile.callerName,
              photoPath: profile.photoPath,
              size: 120,
            ),
            const SizedBox(height: 24),
            Text(
              profile.callerName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              profile.callerNumber.isEmpty
                  ? profile.callType.inCallLabel(l10n)
                  : profile.callerNumber,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.65),
                fontSize: 16,
              ),
            ),
            const Spacer(flex: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RoundToggle(
                  active: speakerOn,
                  icon: Icons.volume_up_rounded,
                  label: l10n.speaker,
                  onPressed: onToggleSpeaker,
                ),
                CallActionButton(
                  color: const Color(0xFFE74C3C),
                  icon: Icons.call_end_rounded,
                  label: l10n.end,
                  onPressed: onHangUp,
                  size: 78,
                ),
                _RoundToggle(
                  active: false,
                  icon: Icons.mic_off_rounded,
                  label: l10n.mute,
                  onPressed: () {},
                  enabled: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundToggle extends StatelessWidget {
  const _RoundToggle({
    required this.active,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? Colors.white
        : Colors.white.withValues(alpha: enabled ? 0.14 : 0.06);
    final fg = active
        ? Colors.black87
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
              width: 64,
              height: 64,
              child: Icon(icon, color: fg),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: enabled ? 0.85 : 0.35),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
