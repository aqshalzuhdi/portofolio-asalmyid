part of 'shared.dart';

class Config {
  static bool get isDebug => dotenv.env['DEBUG']?.toLowerCase() == 'true';
  static String get environment => dotenv.env['ENVIRONMENT'].toString().toLowerCase();
}