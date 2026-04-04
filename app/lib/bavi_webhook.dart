import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:omi/bavi_config.dart';
import 'package:omi/utils/logger.dart';

/// Buffers raw BLE audio bytes and POSTs them to the Bavi webhook every 5 seconds.
///
/// Expects Opus-encoded audio with the 3-byte BLE header already stripped.
class BaviWebhookSender {
  static final BaviWebhookSender _instance = BaviWebhookSender._internal();
  factory BaviWebhookSender() => _instance;
  BaviWebhookSender._internal();

  final List<int> _buffer = [];
  Timer? _flushTimer;
  bool _running = false;
  int _postCount = 0;
  int _errorCount = 0;

  String get _url =>
      '$baviWebhookUrl/audio/$baviWebhookSecret?encoding=opus&sample_rate=16000&uid=pendant';

  void start() {
    if (_running) return;
    _running = true;
    _buffer.clear();
    _postCount = 0;
    _errorCount = 0;
    _flushTimer = Timer.periodic(const Duration(seconds: 5), (_) => _flush());
    Logger.debug('[BaviWebhook] started, posting to $baviWebhookUrl');
  }

  void stop() {
    _running = false;
    _flushTimer?.cancel();
    _flushTimer = null;
    // Flush remaining bytes
    if (_buffer.isNotEmpty) _flush();
    Logger.debug('[BaviWebhook] stopped. total POSTs=$_postCount errors=$_errorCount');
  }

  /// Add audio bytes (already header-stripped) to the buffer.
  void addBytes(List<int> bytes) {
    if (!_running) return;
    _buffer.addAll(bytes);
  }

  Future<void> _flush() async {
    if (_buffer.isEmpty) return;

    final payload = Uint8List.fromList(_buffer);
    _buffer.clear();

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/octet-stream'},
        body: payload,
      ).timeout(const Duration(seconds: 10));

      _postCount++;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Logger.debug('[BaviWebhook] POST #$_postCount OK (${payload.length} bytes)');
      } else {
        _errorCount++;
        Logger.debug('[BaviWebhook] POST #$_postCount failed: ${response.statusCode}');
      }
    } catch (e) {
      _errorCount++;
      Logger.debug('[BaviWebhook] POST error: $e');
    }
  }
}
