import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:oncash_customer/api_service/status_code_handler.dart';
import 'package:oncash_customer/utils/common_import.dart';

class ApiService {
  // GET Request
  static Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    appLog('GET request to: $url');
    try {
      final response = await http.get(url);
      return _handleResponse(response);
    } catch (e) {
      throw Exception('GET request error: $e');
    }
  }

  static Future<dynamic> getWithToken(
    String endpoint, {
    int? page,
    int? limit,
    String? sortBy,
    double? minimumRating,
    double? distance,
  }) async {
    // Construct the base URL
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');

    // Append the page parameter if it is provided
    final uri = page != null
        ? url.replace(queryParameters: {'page': page.toString()})
        : url;

    appLog('GET request to: $uri');

    // Read token from GetStorage
    final token = SessionStorage.token;
    appLog("From API: $token");

    try {
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Include Bearer token
        },
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('GET request error: $e');
    }
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    appLog('POST request to: $url');
    appLog('Request body: $body');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('POST request error: $e');
    }
  }

  static Future<dynamic> postWithToken(
    String endpoint,
    Map<String, dynamic> body, {
    XFile? file,
    String? fileKeyName,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    appLog('POST request (multipart/form-data) to: $url');

    final token = SessionStorage.token;
    appLog("From API : Bearer $token");

    try {
      final request = http.MultipartRequest('POST', url);

      // Headers
      request.headers.addAll({'Authorization': 'Bearer $token'});

      // Fields
      body.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // File
      if (file != null) {
        final fileBytes = await file.readAsBytes();

        final multipartFile = http.MultipartFile.fromBytes(
          fileKeyName ?? 'image', // "image"
          fileBytes,
          filename: file.name, // ✅ correct
          contentType: MediaType('image', 'jpeg'), // ✅ important
        );

        request.files.add(multipartFile);

        appLog('Added file: ${file.name}');
        appLog('Size: ${fileBytes.length}');
      }

      appLog(
        'Request has ${request.files.length} file(s) and ${request.fields.length} field(s)',
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      appLog("Response status: ${response.statusCode}");
      appLog("Response body: ${response.body}");

      return _handleResponse(response);
    } catch (e) {
      appLog('POST multipart request error: $e');
      throw Exception('POST request error: $e');
    }
  }

  // Common Response Handler
  static dynamic _handleResponse(http.Response response) {
    appLog('Response status: ${response.statusCode}');
    appLog('Response body: ${response.body}');
    if (StatusCodeHandler.handle(response.statusCode)) {
      return jsonDecode(response.body);
    } else {
      throw Exception('HTTP error: ${response.statusCode}');
    }
  }
}
