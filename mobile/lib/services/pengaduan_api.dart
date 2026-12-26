import 'dart:convert';
import 'package:http/http.dart' as http;

const base = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);
String token = '';
Future<Map> api(String path, [Map? body]) async {
  final edit = path == 'reports' && body?['id'] != null;
  if (edit) path += '/${body!["id"]}';
  final url = Uri.parse('$base/$path');
  final headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
  final http.Response res;
  if (body == null) {
    res = await http.get(url, headers: headers);
  } else if (!edit) {
    res = await http.post(url, headers: headers, body: jsonEncode(body));
  } else if (body['action'] == 'Hapus') {
    res = await http.delete(url, headers: headers, body: jsonEncode(body));
  } else {
    res = await http.patch(url, headers: headers, body: jsonEncode(body));
  }
  final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
  if (res.statusCode >= 400)
    throw Exception(data['errors'] ?? data['message'] ?? 'Gagal');
  return data;
}
