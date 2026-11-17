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
    if (Config.isDebug) { // || Config.environment != 'production' && !kReleaseMode
      debugPrint(message.toString());
    }
  }

  static String? toStringSafe(dynamic value) {
    return value?.toString();
  }

  static int? toIntSafe(dynamic value) {
    if(value == null) return null;
    if(value is int) return value;
    if(value is num) return value.toInt();

    return int.tryParse(value.toString());
  }

  static double? toDoubleSafe(dynamic value) {
    if(value == null) return null;
    if(value is double) return value;
    if(value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  static String formatDateTime(dynamic value) {
    value = toStringSafe(value);

    if(value == null || value.isEmpty) return '-';

    try {
      return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(value).toLocal());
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
}
