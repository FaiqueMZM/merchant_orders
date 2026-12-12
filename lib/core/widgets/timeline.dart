import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                            color: AppColors.primaryLight, shape: BoxShape.circle),
                      ),
                      if (i != children.length - 1)
                        Expanded(
                          child: Container(
                              width: 2,
                              color: AppColors.primaryLight.withValues(alpha: 0.5)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i == children.length - 1 ? 0 : 22),
                    child: children[i],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}