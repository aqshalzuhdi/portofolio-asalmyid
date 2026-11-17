part of 'service.dart';

class ApiService {
  Future<Map<String, dynamic>> exec(
    String pagename,
    HttpMethod method, {
    dynamic param,
    Map<String, dynamic>? queryParameter,
    Map<String, String>? customHeaders,
    http.Client? client,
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

      if (request.statusCode == 400) {
        number = 10;
        return {
          "status": false,
          "message": result['message'].toString(),
          "exception": {"status": false},
        };
      }
      if (request.statusCode == 401 || request.statusCode == 405) {
        number = 11;
        return {
          "status": false,
          "message": result['message'] ?? 'Unauthorized',
          "exception": {"status": false},
        };
      }
      if (request.statusCode == 403) {
        number = 12;
        return {
          "status": false,
          "message": result['message'] ?? 'Internal server error',
          "exception": {"status": false},
        };
      }
      if (request.statusCode == 404) {
        number = 13;
        return {
          "status": false,
          "message": result['message'] ?? 'Page not available on this time!',
          "exception": {"status": false},
        };
      }
      if (request.statusCode == 500) {
        number = 14;
        return {
          "status": false,
          "message": "Internal server error, cannot fetch your request.",
          "exception": {
            "status": true,
            "image": "image_exception.png",
            "title": "500",
            "subTitle": "Internal Server Error",
            "message": "Cannot fetch your request.",
            "button": "refresh",
          },
        };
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

      return {
        "status": false,
        "message": "No connection",
        "exception": {
          "status": true,
          "image": "no_connection.png",
          "title": "No connection",
          "subTitle": "Cannot resolve your connection",
          "message": "Please check your connection",
          "button": "refresh",
        },
      };
    } on HttpException {
      return {
        "status": false,
        "message": "The page you request is not available",
        "exception": {
          "status": true,
          "image": "404_notfound.png",
          "title": "404",
          "subTitle": "Page not found",
          "message": "The page not available on this time!",
          "button": "return",
        },
      };
    } on FormatException catch (e, stackTrace) {
      
         Utils.log('========== SOCKET EXCEPTION ==========');
         Utils.log('Message  : ${e.message}');
         Utils.log('Source   : ${e.source}');
         Utils.log('Stack    : $stackTrace');
         Utils.log('======================================');

      return {
        "status": false,
        "message": "Bad response format",
        "exception": {
          "status": true,
          "image": "error_others.png",
          "title": "404",
          "subTitle": "Bad response format",
          "message": "Cannot resolve your request",
          "button": "return",
        },
      };
    } catch (e) {
      return {
        "status": false,
        "message":
            ((debug) ? ("exception ") + e.toString() : ("")) +
            ("at: 0x0000") +
            number.toString(),
        "exception": {
          "status": true,
          "image": "error_others.png",
          "title": "Sorry!",
          "subTitle": "Error encountered from the application",
          "message": "Please restart your application",
          "button": "restart",
        },
      };
    }
  }
}
