part of 'widget.dart';

class ButtonWidget extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;
  final bool isLoading;
  final VoidCallback onPressed;

  const ButtonWidget({
    super.key,
    required this.text,
    this.icon,
    required this.color,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: (isLoading) ? color.withValues(alpha: 0.5) : color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: (isLoading) ? null : onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                (isLoading) ? 'Loading...' : text,
                style: textStyle.copyWith(
                  color: kWhiteColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (icon != null)
                Row(
                  children: [
                    const SizedBox(width: 8),
                    Icon(icon, color: kWhiteColor, size: 22),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
