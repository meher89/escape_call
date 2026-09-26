import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fake_call_providers.dart';
import 'fake_call_session.dart';
import 'widgets/in_call_view.dart';
import 'widgets/incoming_call_view.dart';

/// Full-screen fake incoming call — original Escape Call design (not an OEM clone).
class FakeCallScreen extends ConsumerStatefulWidget {
  const FakeCallScreen({
    super.key,
    required this.profileId,
    this.callerName,
    this.callerNumber,
  });

  static const String routeName = '/fake-call';

  final String profileId;
  final String? callerName;
  final String? callerNumber;

  static FakeCallScreen fromRouteArgs(Object? args) {
    if (args is FakeCallRouteArgs) {
      return FakeCallScreen(
        profileId: args.profileId,
        callerName: args.callerName,
        callerNumber: args.callerNumber,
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
    final lift = night ? 0.04 : 0.14;
    final midDarken = night ? 0.58 : 0.32;
    final edgeDarken = night ? 0.84 : 0.58;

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
              gradient: RadialGradient(
                center: const Alignment(0, -0.35),
                radius: 1.15,
                colors: [
                  Color.lerp(base, Colors.white, lift)!,
                  Color.lerp(base, Colors.black, midDarken)!,
                  Color.lerp(base, Colors.black, edgeDarken)!,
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
                      key: const ValueKey('in-call'),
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
                      key: const ValueKey('incoming'),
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
  });

  final String profileId;
  final String? callerName;
  final String? callerNumber;
}
