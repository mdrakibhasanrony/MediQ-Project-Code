// Conditional import: Android/iOS/desktop-e dart:io HttpClient,
// web (Edge) build-e stub, jate web compile na bhenge mock fallback chole.
export 'api_stub.dart' if (dart.library.io) 'api_io.dart';
