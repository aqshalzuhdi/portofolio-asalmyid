part of 'shared.dart';

void snackbarMessage(
  BuildContext context, {
  required String text,
  required bool isError,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text, style: textStyle.copyWith(color: kWhiteColor)),
      backgroundColor: (isError) ? Colors.red : kBaseColor,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

void floatingSnackbarMessage(
  BuildContext context, {
  required String text,
  required bool isError,
}) {
  showModalBottomSheet<void>(
    context: context,
    barrierColor: const Color.fromRGBO(0, 0, 0, 0),
    builder: (BuildContext ctx) {
      Future.delayed(const Duration(seconds: 3), () {
        try {
          Get.back();
        } catch (e) {}
      });

      return Container(
        width: double.infinity,
        color: isError ? Colors.red : kBaseColor,
        padding: const EdgeInsets.all(12),
        child: Text(text, style: textStyle.copyWith(color: kWhiteColor)),
      );
    },
  );
}
