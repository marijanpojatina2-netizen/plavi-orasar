import 'dart:convert';
import 'package:http/http.dart' as http;

const baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:4000');

Future<List<Map<String,dynamic>>> fetchSectors() async {
  final r = await http.get(Uri.parse('$baseUrl/api/sectors'));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
  return (json.decode(r.body) as List).cast<Map<String,dynamic>>();
}

Future<Map<String,dynamic>> createOrder(int sectorId, int qty) async {
  final r = await http.post(Uri.parse('$baseUrl/api/orders'), headers:{'Content-Type':'application/json'}, body: json.encode({'sectorId':sectorId,'qty':qty}));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
  return json.decode(r.body) as Map<String,dynamic>;
}

Future<void> saveCustomer(int orderId, Map<String,dynamic> payload) async {
  final r = await http.put(Uri.parse('$baseUrl/api/orders/$orderId/customer'), headers:{'Content-Type':'application/json'}, body: json.encode(payload));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
}

Future<void> sendEmail(int orderId) async {
  final r = await http.post(Uri.parse('$baseUrl/api/orders/$orderId/send-email'));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
}

Future<void> remind(int orderId) async {
  final r = await http.post(Uri.parse('$baseUrl/api/orders/$orderId/remind'));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
}

Future<void> cancelOrder(int orderId) async {
  final r = await http.post(Uri.parse('$baseUrl/api/orders/$orderId/cancel'));
  if (r.statusCode>=400) { throw Exception('API error: ${r.body}'); }
}
