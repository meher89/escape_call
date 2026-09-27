import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/call_type.dart';
import 'fake_call_providers.dart';
import 'fake_call_session.dart';
import 'widgets/in_call_view.dart';
import 'widgets/incoming_call_view.dart';

/// Full-screen fake incoming call — phone / WhatsApp / Messenger skins.
class FakeCallScreen extends ConsumerStatefulWidget {
  const FakeCallScreen({
    super.key,
    required this.profileId,
    this.callerName,
    this.callerNumber,
    this.callType,
  });

  static const String routeName = '/fake-call';

  final String profileId;
  final String? callerName;
  final String? callerNumber;
  final CallType? callType;

  static FakeCallScreen fromRouteArgs(Object? args) {
    if (args is FakeCallRouteArgs) {
      return FakeCallScreen(
        profileId: args.profileId,
        callerName: args.callerName,
        callerNumber: args.callerNumber,
        callType: args.callType,
      );
    }
    if (args is String) {
      return FakeCallScreen(profileId: args);
    }
    return const FakeCallScreen(profileId: '');
  }

  @override
  ConsumerState<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends ConsumerState<FakeCallScreen> {
  @override
  void initState() {
    super.initState();
    // Provider writes are not allowed during initState/build — defer them.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(activeFakeCallProfileIdProvider.notifier).set(widget.profileId);
      ref.read(activeFakeCallRouteFallbackProvider.notifier).set(
            FakeCallRouteFallback(
              callerName: widget.callerName,
              callerNumber: widget.callerNumber,
              callType: widget.callType,
            ),
          );
      ref.read(fakeCallSessionProvider.notifier).start();
    });
  }

  Future<void> _leave() async {
    ref.read(activeFakeCallProfileIdProvider.notifier).set(null);
    ref.read(activeFakeCallRouteFallbackProvider.notifier).set(null);
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onDecline() async {
    await ref.read(fakeCallSessionProvider.notifier).decline();
    await _leave();
  }

  Future<void> _onHangUp() async {
    await ref.read(fakeCallSessionProvider.notifier).hangUp();
    await _leave();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeFakeCallProfileProvider);
    final session = ref.watch(fakeCallSessionProvider);

    if (profile == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white54),
        ),
      );
    }

    final base = Color(profile.backgroundColor);
    final systemDark = Theme.of(context).brightness == Brightness.dark;
    final night = profile.isNightMode || systemDark;
    final isChatApp = profile.callType != CallType.phone;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await _onDecline();
        },
        child: Scaffold(
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            decoration: BoxDecoration(
              gradient: isChatApp
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(base, Colors.black, night ? 0.12 : 0.04)!,
                        base,
                        Color.lerp(base, Colors.black, night ? 0.45 : 0.28)!,
                      ],
                    )
                  : RadialGradient(
                      center: const Alignment(0, -0.35),
                      radius: 1.15,
                      colors: [
                        Color.lerp(base, Colors.white, night ? 0.04 : 0.14)!,
                        Color.lerp(base, Colors.black, night ? 0.58 : 0.32)!,
                        Color.lerp(base, Colors.black, night ? 0.84 : 0.58)!,
                      ],
                      stops: const [0, 0.55, 1],
                    ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: session.phase == FakeCallPhase.inCall
                  ? InCallView(
                      key: ValueKey('in-call-${profile.callType.name}'),
                      profile: profile,
                      elapsed: session.elapsed,
                      speakerOn: session.speakerOn,
                      onToggleSpeaker: () {
                        ref
                            .read(fakeCallSessionProvider.notifier)
                            .toggleSpeaker();
                      },
                      onHangUp: _onHangUp,
                    )
                  : IncomingCallView(
                      key: ValueKey('incoming-${profile.callType.name}'),
                      profile: profile,
                      onAnswer: () {
                        ref.read(fakeCallSessionProvider.notifier).answer();
                      },
                      onDecline: _onDecline,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class FakeCallRouteArgs {
  const FakeCallRouteArgs({
    required this.profileId,
    this.callerName,
    this.callerNumber,
    this.callType,
  });

  final String profileId;
  final String? callerName;
  final String? callerNumber;
  final CallType? callType;
}
