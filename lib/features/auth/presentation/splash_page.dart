import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../bloc/auth_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const String _gifPath = 'assets/images/logo.gif';

  static const Duration _minDuration = Duration(milliseconds: 800);
  static const Duration _maxDuration = Duration(seconds: 6);

  Duration? _gifDuration;
  DateTime? _shownAt;
  bool _timerStarted = false;
  bool _minTimeDone = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _measureGif();
  }

  Future<void> _measureGif() async {
    var total = Duration.zero;
    try {
      final data = await rootBundle.load(_gifPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      for (var i = 0; i < codec.frameCount; i++) {
        final frame = await codec.getNextFrame();
        total += frame.duration;
        frame.image.dispose();
      }
      codec.dispose();
    } catch (_) {}

    if (total < _minDuration) {
      _gifDuration = _minDuration;
    } else if (total > _maxDuration) {
      _gifDuration = _maxDuration;
    } else {
      _gifDuration = total;
    }
    _startTimerIfReady();
  }

  void _onImageFrame() {
    _shownAt ??= DateTime.now();
    _startTimerIfReady();
  }

  void _startTimerIfReady() {
    if (_timerStarted || _gifDuration == null || _shownAt == null) return;
    _timerStarted = true;

    final elapsed = DateTime.now().difference(_shownAt!);
    final remaining = _gifDuration! - elapsed;
    Timer(remaining.isNegative ? Duration.zero : remaining, () {
      _minTimeDone = true;
      _goNextIfReady();
    });
  }

  void _goNextIfReady() {
    if (!mounted || _navigated || !_minTimeDone) return;
    final state = context.read<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      _navigated = true;
      context.go('/dashboard');
    } else if (state is AuthUnauthenticated) {
      _navigated = true;
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, _) => _goNextIfReady(),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: Image.asset(
            _gifPath,
            height: 200,
            fit: BoxFit.contain,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (frame != null || wasSynchronouslyLoaded) _onImageFrame();
              return child;
            },
            errorBuilder: (_, _, _) {
              _onImageFrame();
              return const SizedBox(height: 200);
            },
          ),
        ),
      ),
    );
  }
}
