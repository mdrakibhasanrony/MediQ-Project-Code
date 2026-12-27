import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Zero-dependency HTTP (package:http lagbe na, pubspec bodlabe na).
/// Render free server ghum theke jagte 50 second porjonto lagte pare,
/// tai timeout lomba rakha hoyeche.
Future<Map<String, dynamic>> apiRequest(
  String method,
  String url, {
  Map<String, dynamic>? body,
  String? token,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 70);
  try {
    final req = await client
        .openUrl(method, Uri.parse(url))
        .timeout(const Duration(seconds: 75));
    req.headers.contentType = ContentType.json;
    if (token != null) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) req.write(jsonEncode(body));
    final res = await req.close().timeout(const Duration(seconds: 75));
    final text = await res.transform(utf8.decoder).join();
    Map<String, dynamic> decoded = {};
    if (text.isNotEmpty) {
      final parsed = jsonDecode(text);
      if (parsed is Map<String, dynamic>) decoded = parsed;
    }
    decoded['_status'] = res.statusCode;
    return decoded;
  } finally {
    client.close(force: true);
  }
}
