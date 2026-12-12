import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'notification_service.dart';
import 'push_banner.dart';

/// Shows a [PushBanner] above whatever screen is open when a push arrives
/// while the app is in the foreground.
class PushListener extends StatefulWidget {
  const PushListener({
    super.key,
    required this.navigatorKey,
    required this.onView,
    required this.child,
  });

  /// Key of the app's root navigator; its overlay is what the banner floats in.
  final GlobalKey<NavigatorState> navigatorKey;

  /// Called when the user taps the banner.
  final VoidCallback onView;

  final Widget child;

  @override
  State<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends State<PushListener> {
  StreamSubscription<PushNotification>? _subscription;
  OverlayEntry? _current;

  @override
  void initState() {
    super.initState();
    _subscription = context
        .read<NotificationService>()
        .foregroundMessages
        .listen(_show);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _removeCurrent();
    super.dispose();
  }

  void _show(PushNotification notification) {
    final overlay = widget.navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    // A newer notification replaces the one on screen.
    _removeCurrent();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => PushBanner(
        notification: notification,
        onTap: widget.onView,
        onClosed: () {
          if (_current == entry) _removeCurrent();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  void _removeCurrent() {
    _current
      ?..remove()
      ..dispose();
    _current = null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
