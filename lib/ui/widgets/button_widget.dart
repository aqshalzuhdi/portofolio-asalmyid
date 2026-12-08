part of 'widget.dart';

class ButtonWidget extends StatelessWidget {
  final String text;
  final String? loadingText;
  final IconData? icon;
  final bool iconLeading;
  final Color color;
  final Color? textColor;
  final Color? borderColor;
  final double height;
  final double borderRadius;
  final double fontSize;
  final bool isLoading;
  final VoidCallback onPressed;

  const ButtonWidget({
    super.key,
    required this.text,
    this.loadingText,
    this.icon,
    this.iconLeading = false,
    required this.color,
    this.textColor,
    this.borderColor,
    this.height = 44,
    this.borderRadius = 8,
    this.fontSize = 14,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = isLoading ? color.withValues(alpha: 0.65) : color;
    final effectiveTextColor = textColor ?? kWhiteColor;
    final effectiveBorderColor = borderColor ?? effectiveBgColor;

    final labelWidget = Text(
      isLoading ? (loadingText ?? 'Loading...') : text,
      style: textStyle.copyWith(
        color: effectiveTextColor,
        fontSize: fontSize,
        fontWeight: semiBold,
        letterSpacing: 0.1,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    final iconWidget = isLoading
        ? SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: effectiveTextColor,
            ),
          )
        : (icon != null
              ? Icon(icon, color: effectiveTextColor, size: 16)
              : null);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: effectiveBgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: isLoading ? null : onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: effectiveBorderColor, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconWidget != null && (iconLeading || isLoading)) ...[
                  iconWidget,
                  const SizedBox(width: 8),
                ],
                Flexible(child: labelWidget),
                if (iconWidget != null && !iconLeading && !isLoading) ...[
                  const SizedBox(width: 8),
                  iconWidget,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}