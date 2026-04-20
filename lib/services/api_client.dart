import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final Duration timeout;
  const ApiClient({this.timeout = const Duration(seconds: 25)});

  Future<Map<String, dynamic>> postJson(
      Uri uri, {
        required Map<String, dynamic> body,
        Map<String, String> headers = const {},
      }) async {
    final merged = <String, String>{
      'Content-Type': 'application/json',
      ...headers,
    };

    final res = await http
        .post(uri, headers: merged, body: jsonEncode(body))
        .timeout(timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw Exception('Unexpected response: ${res.body}');
  }
}
