import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_constants.dart';
import 'dart:developer' as dev;

enum MicroService { ticket, support, reporting, notification }

class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  String _baseUrlFor(MicroService service) {
    switch (service) {
      case MicroService.ticket:
        return AppConstants.ticketServiceBaseUrl;
      case MicroService.support:
        return AppConstants.supportServiceBaseUrl;
      case MicroService.reporting:
        return AppConstants.reportServiceBaseUrl;
      case MicroService.notification:
        return AppConstants.notificationServiceBaseUrl;
    }
  }

  Future<Map<String, dynamic>> get(
    MicroService service,
    String endpoint, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${_baseUrlFor(service)}$endpoint').replace(queryParameters: query);
    final response = await _httpClient.get(uri);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> post(
    MicroService service,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${_baseUrlFor(service)}$endpoint');
    final response = await _httpClient.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> patch(
    MicroService service,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${_baseUrlFor(service)}$endpoint').replace(queryParameters: query);
    final response = await _httpClient.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dev.log('--- API DEBUG ---');
    dev.log('Request: ${response.request?.method} ${response.request?.url}');
    dev.log('Status: ${response.statusCode}');
    dev.log('Response Body: ${response.body}');
    dev.log('-----------------');

    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        return <String, dynamic>{};
      }
      throw Exception('Server returned empty body with status: ${response.statusCode}');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (e) {
      if (response.statusCode < 200 || response.statusCode > 299) {
        throw Exception('Request failed (${response.statusCode}): ${response.body}');
      }
      throw Exception('Failed to parse response JSON: ${response.body}');
    }

    if (response.statusCode < 200 || response.statusCode > 299) {
      String errorMessage = 'Request failed (${response.statusCode})';
      
      if (decoded is Map<String, dynamic>) {
        errorMessage = decoded['message']?.toString() ?? 
                       decoded['detail']?.toString() ?? 
                       decoded['error']?.toString() ?? 
                       response.body;
      } else if (decoded is List) {
        errorMessage = decoded.toString();
      }
      
      throw Exception(errorMessage);
    }

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{'data': decoded};
  }
}
