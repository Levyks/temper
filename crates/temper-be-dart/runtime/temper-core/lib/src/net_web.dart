import 'dart:js_interop';

import 'async.dart';
import 'net.dart';

extension type _Headers(JSObject _) implements JSObject {
  external String? get(String name);
}

extension type _FetchResponse(JSObject _) implements JSObject {
  external int get status;
  external _Headers get headers;
  external JSPromise<JSString> text();
}

@JS('fetch')
external JSPromise<_FetchResponse> _fetch(String url, JSAny? options);

Future<NetResponse> sendWithPlatform(
  String url,
  String method,
  String? body,
  String? mimeType,
) async {
  final options = <String, Object?>{
    'method': method,
    if (body != null) 'body': body,
    if (body != null && mimeType != null)
      'headers': <String, Object?>{'Content-Type': mimeType},
  };
  return _Response(await _fetch(url, options.jsify()).toDart);
}

final class _Response implements NetResponse {
  _Response(this._response);

  final _FetchResponse _response;

  @override
  int get status => _response.status;

  @override
  String? get contentType => _response.headers.get('Content-Type');

  // Read once, however often it's asked for.
  @override
  late final Future<String?> bodyContent =
      trackIo(_response.text().toDart.then((text) => text.toDart));
}
