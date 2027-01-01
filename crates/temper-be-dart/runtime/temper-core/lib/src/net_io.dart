import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'async.dart';
import 'net.dart';

Future<NetResponse> sendWithPlatform(
  String url,
  String method,
  String? body,
  String? mimeType,
) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, Uri.parse(url));
    if (body != null) {
      if (mimeType != null) {
        request.headers.set(HttpHeaders.contentTypeHeader, mimeType);
      }
      final bytes = utf8.encode(body);
      request.contentLength = bytes.length;
      request.add(bytes);
    }
    return _Response(await request.close());
  } finally {
    // Once what's in flight is done.
    client.close();
  }
}

final class _Response implements NetResponse {
  _Response(this._response);

  final HttpClientResponse _response;

  @override
  int get status => _response.statusCode;

  @override
  String? get contentType =>
      _response.headers.value(HttpHeaders.contentTypeHeader);

  // Read once, however often it's asked for.
  @override
  late final Future<String?> bodyContent = trackIo(_read());

  Future<String?> _read() async {
    final bytes = BytesBuilder(copy: false);
    await _response.forEach(bytes.add);
    final charset = _response.headers.contentType?.charset;
    final encoding = Encoding.getByName(charset) ?? utf8;
    return encoding == utf8
        ? utf8.decode(bytes.takeBytes(), allowMalformed: true)
        : encoding.decode(bytes.takeBytes());
  }
}
