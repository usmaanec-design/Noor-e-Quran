import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

void openUrlWeb(String url) {
  web.window.open(url, '_blank');
}

void downloadPngWeb(Uint8List bytes, String fileName) {
  final jsArray = bytes.toJS;
  final blob = web.Blob(
    [jsArray].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );
  final blobUrl = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = blobUrl
    ..download = fileName;
  anchor.click();
  web.URL.revokeObjectURL(blobUrl);
}
