part of 'widget.dart';

class InputFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final Widget? suffixIcon;

  const InputFieldWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textStyle.copyWith(
            fontSize: 14,
            fontWeight: bold,
            color: kGreyColor,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFFF4F5FA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            style: TextStyle(
              fontSize: 14,
              fontWeight: medium,
              color: Color(0xFF1E1E2D),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: textStyle.copyWith(
                color: Color(0xFFA0A3BD),
                fontSize: 14,
                fontWeight: regular,
              ),
              prefixIcon: Icon(prefixIcon, color: Color(0xFF6E7191)),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
