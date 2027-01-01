import 'async.dart';
import 'net_web.dart' if (dart.library.io) 'net_io.dart';

/// An HTTP response: std's `NetResponse`.
abstract interface class NetResponse {
  int get status;
  String? get contentType;
  Future<String?> get bodyContent;
}

/// What sends std's requests, which a host may replace.
typedef NetClient = Future<NetResponse> Function(
  String url,
  String method,
  String? body,
  String? mimeType,
);

NetClient _client = sendWithPlatform;

/// Sends std's requests through [client], or the platform's own
/// (`HttpClient`, or a browser's `fetch`) for null.
void setNetClient(NetClient? client) => _client = client ?? sendWithPlatform;

Future<NetResponse> sendRequest(
  String url,
  String method,
  String? body,
  String? mimeType,
) =>
    trackIo(Future.sync(() => _client(url, method, body, mimeType)));
