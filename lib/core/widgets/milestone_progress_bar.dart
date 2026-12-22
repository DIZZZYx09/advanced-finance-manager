import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class MilestoneProgressBar extends StatelessWidget {
  final double ratio;
  final double height;
  final Color color;

  const MilestoneProgressBar({
    super.key,
    required this.ratio,
    this.height = 12,
    this.color = AppColors.tealAccent,
  });

  @override
  Widget build(BuildContext context) {
    final safe = ratio.clamp(0.0, 1.0);
    final theme = Theme.of(context);
    final trackColor = theme.colorScheme.surfaceContainerHighest;
    final tickColor = theme.cardTheme.color ?? theme.colorScheme.surface;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: Stack(
              children: [
                Container(width: width, height: height, color: trackColor),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  width: width * safe,
                  height: height,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
                for (final tick in [0.25, 0.50, 0.75])
                  Positioned(
                    left: width * tick - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: tickColor),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}