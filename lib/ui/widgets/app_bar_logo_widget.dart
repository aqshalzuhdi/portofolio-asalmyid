part of 'widget.dart';

class AppBarLogoWidget extends StatelessWidget {
  final String? alternativeText;

  const AppBarLogoWidget({super.key, this.alternativeText});

  @override
  Widget build(BuildContext context) {
    return (alternativeText != null)
        ?
          // Row(
          //   mainAxisSize: MainAxisSize.min,
          //   children: [
          //     Flexible(
          //       child: Image.asset(
          //         'assets/images/icon-asalmyid.png',
          //         width: 32,
          //         height: 32,
          //         fit: BoxFit.contain,
          //       ),
          //     ),
          //     const SizedBox(width: 8),
          //     Text(
          //       alternativeText!,
          //       style: textStyle.copyWith(
          //         fontSize: 18,
          //         fontWeight: bold,
          //         color: kBlackColor,
          //       ),
          //     ),
          //   ],
          // )
          Column(
            mainAxisSize: MainAxisSize.min,
            // mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alternativeText!,
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: semiBold,
                  color: kBlackColor,
                ),
              ),
              const SizedBox(height: 4),
              Image.asset(
                'assets/images/logo-asalmyid.png',
                width: MediaQuery.of(context).size.width * 0.3,
                fit: BoxFit.contain,
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/logo-asalmyid.png',
                width: MediaQuery.of(context).size.width * 0.3,
                fit: BoxFit.contain,
              ),
              // const SizedBox(height: 4),
              // Text(
              //   'Dashboard',
              //   style: textStyle.copyWith(
              //     fontWeight: semiBold,
              //     fontSize: 14,
              //     color: kGreyColor,
              //   ),
              // ),
            ],
          );
  }
}
