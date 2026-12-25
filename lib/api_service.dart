
import 'dart:convert';
import 'package:http/http.dart' as http;

class NXTRApiService {
  // عنوان خادمك الخاص، سننشئه في الخطوة التالية
  static const String serverUrl = 'YOUR_BACKEND_URL';

  Future<String> sendMessage(
    List<Map<String, dynamic>> messages,
  ) async {
    final response = await http.post(
      Uri.parse('$serverUrl/chat'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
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
