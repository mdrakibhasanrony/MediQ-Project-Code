/// Web (Edge/Chrome) build-e dart:io nai, tai API call hobe na;
/// main.dart tokhon mock fallback dekhabe. Asol target Android APK.
Future<Map<String, dynamic>> apiRequest(
  String method,
  String url, {
  Map<String, dynamic>? body,
  String? token,
}) async {
  throw UnsupportedError('Web build-e live API nai, APK-te cholbe');
}
