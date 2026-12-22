import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class BudgetProgressBar extends StatelessWidget {
  final double spent;
  final double limit;
  final double height;
  final Duration duration;

  const BudgetProgressBar({
    super.key,
    required this.spent,
    required this.limit,
    this.height = 8,
    this.duration = const Duration(milliseconds: 450),
  });

  @override
  Widget build(BuildContext context) {
    final ratio = limit <= 0 ? 0.0 : (spent / limit);
    final clamped = ratio.clamp(0.0, 1.0);

    final Color barColor;
    if (ratio >= 1.0) {
      barColor = AppColors.exceededCrimson;
    } else if (ratio >= 0.8) {
      barColor = AppColors.warningAmber;
    } else {
      barColor = AppColors.tealAccent;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: clamped, end: clamped),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            backgroundColor: Theme.of(context).dividerColor.withValues(alpha: 0.25),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        );
      },
    );
  }
}