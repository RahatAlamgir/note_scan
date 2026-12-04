import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/services/incoming_file_service.dart';

/// [IncomingFileService] over the Android channel in `MainActivity.kt`, which
/// copies the shared file into the app cache and sends its path.
class IncomingFileServiceImpl implements IncomingFileService {
  IncomingFileServiceImpl() {
    _channel.setMethodCallHandler((call) async {
      final path = call.arguments;
      if (call.method == 'opened' && path is String) _controller.add(path);
    });
  }

  static const _channel = MethodChannel('notescan/incoming');
  final _controller = StreamController<String>.broadcast();

  @override
  Stream<String> get opened => _controller.stream;

  @override
  Future<String?> takeInitial() async {
    try {
      return await _channel.invokeMethod<String>('takeInitial');
    } on MissingPluginException {
      return null; // not Android (tests, desktop)
    }
  }
}
