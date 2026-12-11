import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../bloc/auth_bloc.dart';

/// Loading page showing the animated merchant logo. Decides where to go next
/// once the bloc has checked for a saved session.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go('/dashboard');
        } else if (state is AuthUnauthenticated) {
          context.go('/login');
        }
      },
      child: const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: AppLogo(size: 200, assetPath: 'assets/images/logo.gif'),
        ),
      ),
    );
  }
}
