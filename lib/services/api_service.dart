import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // IMPORTANT: Update this with your server's IP address
  static const String baseUrl = 'http://192.168.1.3:8080';

  Future<Map<String, dynamic>> getTelexes(int page, int size) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/telex?page=$page&size=$size'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 204) {
        return {
          'content': [],
          'currentPage': 0,
          'pageSize': size,
          'totalElements': 0,
          'totalPages': 0
        };
      } else {
        throw Exception('Failed to load telex data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }
}