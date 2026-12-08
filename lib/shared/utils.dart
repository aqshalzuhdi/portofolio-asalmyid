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

  static DateTime? parseDateTimeSafe(dynamic value) {
    final raw = toStringSafe(value)?.trim();
    if (raw == null || raw.isEmpty) return null;

    final isoParsed = DateTime.tryParse(raw);
    if (isoParsed != null) {
      return isoParsed.isUtc ? isoParsed.toLocal() : isoParsed;
    }

    const patterns = [
      'dd/MM/yyyy HH:mm:ss',
      'dd/MM/yyyy HH:mm',
      'dd/MM/yyyy',
      'MM/dd/yyyy HH:mm:ss',
      'MM/dd/yyyy HH:mm',
      'MM/dd/yyyy',
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-dd HH:mm',
    ];

    for (final pattern in patterns) {
      try {
        return DateFormat(pattern).parseStrict(raw);
      } catch (_) {}
    }

    return null;
  }

  static String formatInputDateTime(DateTime value) {
    return DateFormat('dd/MM/yyyy HH:mm').format(value);
  }

  static String normalizeApiDateTime(dynamic value) {
    final parsed = parseDateTimeSafe(value);
    if (parsed != null) {
      return formatInputDateTime(parsed);
    }
    return toStringSafe(value)?.trim() ?? '';
  }

  static String formatDateTime(dynamic value, {bool withDay = false}) {
    final parsed = parseDateTimeSafe(value);
    if (parsed == null) return '-';

    final day = withDay ? 'EEE, ' : '';
    try {
      return DateFormat('${day}dd MMM yyyy, HH:mm').format(parsed);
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