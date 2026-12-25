import 'dart:convert';
import 'package:http/http.dart' as http;

class NXTRApiService {
  final String apiUrl;
  final String apiKey;
  final String model;

  NXTRApiService({
    required this.apiUrl,
    this.apiKey = '',
    this.model = '',
  });

  Future<String> sendMessage(
    List> messages,
  ) async {
    final uri = Uri.parse(
      apiUrl.endsWith('/chat') ? apiUrl : '$apiUrl/chat',
    );

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('فشل الاتصال بالخادم: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    return data['reply'].toString();
  }
}
