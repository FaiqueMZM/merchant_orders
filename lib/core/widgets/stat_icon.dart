import 'package:material_ui/material_ui.dart';

class StatIcon extends StatelessWidget {
  const StatIcon({
    super.key,
    required this.icon,
    required this.color,
    this.assetPath,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final String? assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );

    if (assetPath == null) return fallback;
    return Image.asset(
      assetPath!,
      width: size,
      height: size,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
