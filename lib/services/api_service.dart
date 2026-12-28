part of 'service.dart';

class ApiService {
  Future<Map<String, dynamic>> exec(
    String pagename,
    HttpMethod method, {
    dynamic param,
    Map<String, dynamic>? queryParameter,
    Map<String, String>? customHeaders,
    http.Client? client,
    bool skipAuthRefresh = false,
  }) async {
    await dotenv.load();

    bool debug = bool.parse(dotenv.get('DEBUG', fallback: '0'));
    String schemeURL = dotenv.get('API_SCHEME_URL', fallback: 'http');
    String baseURL = dotenv.get('API_BASE_URL', fallback: 'localhost');
    String basePATH = dotenv.get('API_BASE_PATH', fallback: '/');

    int number = 0;
    try {
      number = 1;
      client ??= http.Client();

      number = 2;
      String action = pagename;
      if (method == HttpMethod.GET) {
        action += (param != null) ? ('/') + param.toString() : '';
      }

      number = 3;
      Uri url = (schemeURL == 'http')
          ? Uri.http(baseURL, basePATH + action, queryParameter)
          : Uri.https(baseURL, basePATH + action, queryParameter);

      Map<String, String> headers = {
        'Accept': 'application/json',
        "Content-Type": "application/json",
        "Authorization": "",
      };

      if (customHeaders != null) {
        headers.addAll(customHeaders);
      }

      number = 4;
      dynamic request;

      if (method == HttpMethod.GET) {
        number = 5;
        request = await client.get(url, headers: headers);
      } else if (method == HttpMethod.POST) {
        number = 6;
        request = await client.post(url, headers: headers, body: param);
      } else if (method == HttpMethod.PATCH || method == HttpMethod.PUT) {
        number = 7;
        request = await client.patch(url, headers: headers, body: param);
      } else if (method == HttpMethod.DELETE) {
        number = 8;
        request = await client.delete(url, headers: headers);
      }

      number = 9;
      var result = jsonDecode(request.body);

      final int statusCode =
          (result is Map<String, dynamic> && result['code'] != null)
          ? int.tryParse(result['code'].toString()) ?? request.statusCode
          : request.statusCode;

      if (statusCode == 400) {
        number = 10;
        return buildErrorResponse(
          type: 'HttpException',
          title: '400 Bad Request',
          subTitle: 'Invalid request parameters',
          message: result['message']?.toString() ?? 'Bad request.',
          endpoint: url.toString(),
          statusCode: 400,
          checkpoint: number,
        );
      }
      if (statusCode == 401 &&
          !skipAuthRefresh &&
          !pagename.endsWith('/login') &&
          pagename != '/auth/refresh' &&
          pagename != '/refresh' &&
          pagename != '/auth/logout') {
        final refreshed = await AuthService().refreshSession();
        if (refreshed.unauthorized != true && refreshed.data != null) {
          final newSession = await Session.getSession();
          if (newSession != null && newSession.isNotEmpty) {
            Map<String, dynamic>? retryQuery = queryParameter != null
                ? Map<String, dynamic>.from(queryParameter)
                : null;
            if (retryQuery != null && retryQuery.containsKey('session')) {
              retryQuery['session'] = newSession;
            }

            Map<String, String>? retryHeaders = customHeaders != null
                ? Map<String, String>.from(customHeaders)
                : null;
            if (retryHeaders != null && retryHeaders.containsKey('X-SESSION-KEY')) {
              retryHeaders['X-SESSION-KEY'] = newSession;
            }

            dynamic retryParam = param;
            if (param is String && param.trim().startsWith('{')) {
              try {
                final decoded = jsonDecode(param);
                if (decoded is Map<String, dynamic> && decoded.containsKey('session')) {
                  decoded['session'] = newSession;
                  retryParam = jsonEncode(decoded);
                }
              } catch (_) {}
            }

            return await exec(
              pagename,
              method,
              param: retryParam,
              queryParameter: retryQuery,
              customHeaders: retryHeaders,
              client: client,
              skipAuthRefresh: true,
            );
          }
        }
      }

      if (statusCode == 401 || statusCode == 405) {
        number = 11;
        return buildErrorResponse(
          type: 'HttpException',
          title: '${request.statusCode} Unauthorized',
          subTitle: 'Session expired or access denied',
          message: result['message']?.toString() ?? 'Unauthorized access.',
          endpoint: url.toString(),
          statusCode: request.statusCode,
          checkpoint: number,
        );
      }
      if (statusCode == 403) {
        number = 12;
        return buildErrorResponse(
          type: 'HttpException',
          title: '403 Forbidden',
          subTitle: 'Access restricted',
          message:
              result['message']?.toString() ?? 'You do not have permission.',
          endpoint: url.toString(),
          statusCode: 403,
          checkpoint: number,
        );
      }
      if (statusCode == 404) {
        number = 13;
        return buildErrorResponse(
          type: 'HttpException',
          title: '404 Not Found',
          subTitle: 'Resource not available',
          message:
              result['message']?.toString() ??
              'The requested page is not available.',
          endpoint: url.toString(),
          statusCode: 404,
          checkpoint: number,
        );
      }
      if (request.statusCode == 500) {
        number = 14;
        return buildErrorResponse(
          type: 'HttpException',
          title: '500 Server Error',
          subTitle: 'Internal Server Error',
          message: 'Internal server error, cannot fetch your request.',
          endpoint: url.toString(),
          statusCode: 500,
          osError:
              result['message']?.toString() ?? 'HTTP 500 Internal Server Error',
          stackTrace: StackTrace.current,
          checkpoint: number,
        );
      }

      number = 15;
      return result;
    } on SocketException catch (e, stackTrace) {
      Utils.log('========== SOCKET EXCEPTION ==========');
      Utils.log('Message  : ${e.message}');
      Utils.log('Address  : ${e.address}');
      Utils.log('Port     : ${e.port}');
      Utils.log('OS Error : ${e.osError}');
      Utils.log('Stack    : $stackTrace');
      Utils.log('======================================');

      return buildErrorResponse(
        type: 'SocketException',
        title: 'No connection',
        subTitle: 'Cannot resolve your connection',
        message: 'Please check your connection and ensure Wi-Fi or mobile data is turned on.',
        endpoint: '$schemeURL://$baseURL$basePATH$pagename',
        address: e.address?.address ?? baseURL,
        port: e.port,
        osError: e.osError?.message ?? e.message,
        stackTrace: stackTrace,
        checkpoint: number,
      );
    } on HttpException catch (e, stackTrace) {
      return buildErrorResponse(
        type: 'HttpException',
        title: 'HTTP Error',
        subTitle: 'Communication protocol failure',
        message: e.message,
        endpoint: '$schemeURL://$baseURL$basePATH$pagename',
        osError: e.message,
        stackTrace: stackTrace,
        checkpoint: number,
      );
    } on FormatException catch (e, stackTrace) {
      Utils.log('========== SOCKET EXCEPTION ==========');
      Utils.log('Message  : ${e.message}');
      Utils.log('Source   : ${e.source}');
      Utils.log('Stack    : $stackTrace');
      Utils.log('======================================');

      return buildErrorResponse(
        type: 'FormatException',
        title: 'Bad Response Format',
        subTitle: 'Failed to parse server payload',
        message: 'Server returned an unexpected data structure.',
        endpoint: '$schemeURL://$baseURL$basePATH$pagename',
        address: e.source?.toString(),
        osError: e.message,
        stackTrace: stackTrace,
        checkpoint: number,
      );
    } catch (e, stackTrace) {
      return buildErrorResponse(
        type: e.runtimeType.toString(),
        title: 'Application Error',
        subTitle: 'Unexpected client exception',
        message: debug
            ? e.toString()
            : 'Please try again or restart your application.',
        endpoint: '$schemeURL://$baseURL$basePATH$pagename',
        osError: e.toString(),
        stackTrace: stackTrace,
        checkpoint: number,
      );
    }
  }

  String _extractErrorMessage(Map<dynamic, dynamic> result, {String? fallback}) {
    final baseMessage = result['message']?.toString().trim();
    final details = <String>[];

    final rawErrors = result['errors'];
    if (rawErrors is Map) {
      for (final entry in rawErrors.entries) {
        final val = entry.value;
        if (val is Iterable) {
          for (final item in val) {
            final text = item?.toString().trim() ?? '';
            if (text.isNotEmpty && !details.contains(text)) {
              details.add(text);
            }
          }
        } else if (val is Map) {
          for (final item in val.values) {
            final text = item?.toString().trim() ?? '';
            if (text.isNotEmpty && !details.contains(text)) {
              details.add(text);
            }
          }
        } else if (val != null) {
          final text = val.toString().trim();
          if (text.isNotEmpty && !details.contains(text)) {
            details.add(text);
          }
        }
      }
    } else if (rawErrors is Iterable) {
      for (final item in rawErrors) {
        final text = item?.toString().trim() ?? '';
        if (text.isNotEmpty && !details.contains(text)) {
          details.add(text);
        }
      }
    } else if (rawErrors != null) {
      final text = rawErrors.toString().trim();
      if (text.isNotEmpty) {
        details.add(text);
      }
    }

    if (details.isNotEmpty) {
      final joined = details.join('\n');
      if (baseMessage != null &&
          baseMessage.isNotEmpty &&
          baseMessage.toLowerCase() != 'validation failed.') {
        return '$baseMessage\n$joined';
      }
      return joined;
    }

    if (baseMessage != null && baseMessage.isNotEmpty) {
      return baseMessage;
    }

    return fallback ?? 'Internal Server Error';
  }

  static Map<String, dynamic> buildErrorResponse({
    required String type,
    required String title,
    required String subTitle,
    required String message,
    String button = 'Refresh',
    String? endpoint,
    String? address,
    int? port,
    int? statusCode,
    String? osError,
    StackTrace? stackTrace,
    int checkpoint = 0,
  }) {
    final stackOffset = stackTrace
        ?.toString()
        .split('\n')
        .firstWhere(
          (l) => l.contains('portofolio_backoffice_asalmyid_flutter'),
          orElse: () => '',
        )
        .trim();

    final hasStack = stackOffset != null && stackOffset.isNotEmpty;
    final pointer = '0x0000$checkpoint';

    return {
      'status': false,
      'message': message,
      'exception': {
        'status': true,
        'title': title,
        'subTitle': subTitle,
        'message': message,
        'button': button,
        'endpoint': ?endpoint,
        if (hasStack) 'stackOffset': stackOffset,
        'pointer': pointer,
        'exception': {
          'type': type,
          'statusCode': ?statusCode,
          'address': ?address,
          'port': ?port,
          'osError': ?osError,
        },
      },
    };
  }
}
