part of 'shared.dart';

enum HttpMethod { GET, POST, PUT, PATCH, DELETE }

class Utils {
  static String getGreeting({required String name}) {
    final hour = DateTime.now().hour;

    name = ((name.isNotEmpty) ? (', ') + name : '');

    if (hour < 12) {
      return ('Good Morning') + name + (' 👋');
    } else if (hour < 15) {
      return ('Good Afternoon') + name + (' ☀️');
    } else if (hour < 18) {
      return ('Good Evening') + name + (' 🕒');
    } else {
      return ('Good Night') + name + (' ☕');
    }
  }

  static void log(Object? message) {
    if (Config.isDebug) {
      // || Config.environment != 'production' && !kReleaseMode
      debugPrint(message.toString());
    }
  }

  static String? toStringSafe(dynamic value) {
    return value?.toString();
  }

  static int? toIntSafe(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString());
  }

  static double? toDoubleSafe(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  static String formatDateTime(dynamic value, {bool withDay = false}) {
    value = toStringSafe(value);

    if (value == null || value.isEmpty) return '-';
    
    var day = (withDay) ? 'EEE, ' : '';
    try {
      return DateFormat(day + ('dd MMM yyyy, HH:mm'))
          .format(DateTime.parse(value).toLocal());
    } catch (e) {
      log('formatDateTime catch: $e');
      return '-';
    }
  }

  static Future<PackageInfo> getAppInfo() async {
    return await PackageInfo.fromPlatform();
  }

  static Future<String> getAppVersion() async {
    final info = await getAppInfo();
    return 'v${info.version}+${info.buildNumber}';
  }

  static String generateCvFileName({
    required String companyName,
    required String jobIdentity,
  }) {
    final cleanCompanyName = companyName
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .toUpperCase();

    final cleanJobIdentity = jobIdentity
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .toUpperCase();

    if (cleanJobIdentity.isEmpty) {
      if (cleanCompanyName.isEmpty) return 'CV.pdf';

      return 'CV_$cleanCompanyName.pdf';
    }

    if (cleanCompanyName.isEmpty) return 'CV_$cleanJobIdentity.pdf';

    return 'CV_$cleanCompanyName-$cleanJobIdentity.pdf';
  }

  static bool isNotEmpty(dynamic value) {
    return value != null;
  }
}

extension CurrencyFormat on num {
  String toIdr({int decimalDigits = 0, bool isCompact = false}) {
    return (isCompact)
        ? NumberFormat.compactCurrency(
            locale: 'id_ID',
            symbol: 'Rp',
            decimalDigits: 0,
          ).format(this)
        : NumberFormat.currency(
            locale: 'id-ID',
            symbol: 'Rp',
            decimalDigits: decimalDigits,
          ).format(this);
  }

  int parseCurrencyToInt(String amount) {
    final digits = amount.replaceAll(RegExp(r'[^0-9]'), '');
    return Utils.toIntSafe(digits) ?? 0;
  }
}

abstract interface class AppFailureState {
  String get message;
  Map<String, dynamic> get exception;
}
