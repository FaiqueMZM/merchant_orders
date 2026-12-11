import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Merchant logo. Defaults to the static PNG; the splash page passes the
/// animated GIF instead. Falls back to a simple placeholder if the asset is
/// missing, so the app never crashes over a missing image.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 120,
    this.assetPath = 'assets/images/logo.png',
  });

  /// Height of the logo. The width follows the image's aspect ratio.
  final double size;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _Placeholder(size: size),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: size * 0.6,
            height: size * 0.6,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(size * 0.15),
            ),
            child: Icon(
              Icons.local_shipping_rounded,
              color: Colors.white,
              size: size * 0.33,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'LOGO',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
