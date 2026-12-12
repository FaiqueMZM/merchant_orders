import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_drawer.dart';
import '../../bloc/auth_bloc.dart';

class MerchantDrawer extends StatelessWidget {
  const MerchantDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final merchant = auth is AuthAuthenticated ? auth.merchant : null;

    return AppDrawer(
      merchantName: merchant?.name ?? '',
      merchantEmail: merchant?.email ?? '',
      onLogout: () => context.read<AuthBloc>().add(LogoutRequested()),
    );
  }
}
