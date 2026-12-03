import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../../domain/entities/crop_quad.dart';
import 'document_detector.dart';

/// A background isolate that stays alive and searches live frames for the
/// page. Starting a new isolate for every frame costs time; this one is
/// started once and reused. One search at a time.
class QuadWorker {
  QuadWorker._(this._reply, this._isolate);

  final ReceivePort _reply;
  final Isolate _isolate;
  late final SendPort _send;
  Completer<CropQuad?>? _pending;

  static Future<QuadWorker> start() async {
    final reply = ReceivePort();
    final isolate = await Isolate.spawn(_entry, reply.sendPort);
    final worker = QuadWorker._(reply, isolate);
    final ready = Completer<SendPort>();
    reply.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
        return;
      }
      final waiting = worker._pending;
      worker._pending = null;
      waiting?.complete(message is List ? _toQuad(message.cast<double>()) : null);
    });
    worker._send = await ready.future;
    return worker;
  }

  /// Searches one brightness frame ([rotation] turns it upright first).
  Future<CropQuad?> search(Uint8List gray, int w, int h, int rotation) {
    final done = _pending = Completer<CropQuad?>();
    _send.send([
      TransferableTypedData.fromList([gray]),
      w,
      h,
      rotation,
    ]);
    return done.future;
  }

  void dispose() {
    _pending?.complete(null);
    _pending = null;
    _isolate.kill(priority: Isolate.immediate);
    _reply.close();
  }

  static CropQuad _toQuad(List<double> v) => CropQuad(
    topLeft: NormalizedPoint(v[0], v[1]),
    topRight: NormalizedPoint(v[2], v[3]),
    bottomRight: NormalizedPoint(v[4], v[5]),
    bottomLeft: NormalizedPoint(v[6], v[7]),
  );

  /// Runs inside the isolate.
  static void _entry(SendPort main) {
    final port = ReceivePort();
    main.send(port.sendPort);
    port.listen((message) {
      final m = message as List;
      List<double>? out;
      try {
        final gray = (m[0] as TransferableTypedData).materialize().asUint8List();
        final q = DocumentDetector.detectGray(gray, m[1] as int, m[2] as int, rotation: m[3] as int);
        if (q != null) {
          out = [q.topLeft.x, q.topLeft.y, q.topRight.x, q.topRight.y, q.bottomRight.x, q.bottomRight.y, q.bottomLeft.x, q.bottomLeft.y];
        }
      } on Object {
        out = null;
      }
      main.send(out);
    });
  }
}
