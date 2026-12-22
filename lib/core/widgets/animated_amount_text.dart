import 'package:material_ui/material_ui.dart';
import '../utils/formatters.dart';

class AnimatedAmountText extends StatelessWidget {
  final double amount;
  final String currencySymbol;
  final TextStyle? style;
  final String prefix;
  final Duration duration;

  const AnimatedAmountText({
    super.key,
    required this.amount,
    this.currencySymbol = '₦',
    this.style,
    this.prefix = '',
    this.duration = const Duration(milliseconds: 450),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: amount),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(
          '$prefix${AppFormatters.currency(value, symbol: currencySymbol)}',
          style: (style ?? Theme.of(context).textTheme.headlineMedium)?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}