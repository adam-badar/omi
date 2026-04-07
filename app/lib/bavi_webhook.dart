import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:opus_dart/opus_dart.dart';

import 'package:omi/bavi_config.dart';
import 'package:omi/utils/logger.dart';

/// Decodes Opus BLE audio to PCM16 and POSTs to the Bavi webhook every 5 seconds.
///
/// Each BLE notification is a single Opus packet (after 3-byte header strip).
/// We decode each packet to Int16 PCM immediately, buffer the bytes, then POST
/// raw PCM16 to the webhook which handles WAV conversion + Deepgram.
class BaviWebhookSender {
  static final BaviWebhookSender _instance = BaviWebhookSender._internal();
  factory BaviWebhookSender() => _instance;
  BaviWebhookSender._internal();

  final List<int> _pcmSamples = [];
  Timer? _flushTimer;
  bool _running = false;
  int _postCount = 0;
  int _errorCount = 0;
  SimpleOpusDecoder? _decoder;

  // POST as PCM16 — the webhook already handles this perfectly
  String get _url =>
      '$baviWebhookUrl/audio/$baviWebhookSecret?encoding=pcm16&sample_rate=16000&uid=pendant';

  void start() {
    if (_running) return;
    _running = true;
    _pcmSamples.clear();
    _postCount = 0;
    _errorCount = 0;
    _decoder = SimpleOpusDecoder(sampleRate: 16000, channels: 1);
    _flushTimer = Timer.periodic(const Duration(seconds: 5), (_) => _flush());
    Logger.debug('[BaviWebhook] started, posting PCM16 to $baviWebhookUrl');
  }

  void stop() {
    _running = false;
    _flushTimer?.cancel();
    _flushTimer = null;
    if (_pcmSamples.isNotEmpty) _flush();
    _decoder?.destroy();
    _decoder = null;
    Logger.debug('[BaviWebhook] stopped. total POSTs=$_postCount errors=$_errorCount');
  }

  /// Add a single Opus packet (already header-stripped from BLE) and decode to PCM16 samples.
  void addBytes(List<int> opusPacket) {
    if (!_running || _decoder == null) return;
    if (opusPacket.isEmpty) return;

    try {
      // Decode single Opus packet to Int16 PCM samples
      // SimpleOpusDecoder.decode() returns int samples (Int16 range)
      final samples = _decoder!.decode(input: Uint8List.fromList(opusPacket));
      _pcmSamples.addAll(samples);
    } catch (e) {
      // Skip corrupt/invalid Opus packets silently
    }
  }

  Future<void> _flush() async {
    if (_pcmSamples.isEmpty) return;

    // Convert Int16 samples to little-endian byte pairs (same as Omi's convertToLittleEndianBytes)
    final byteData = ByteData(2 * _pcmSamples.length);
    for (int i = 0; i < _pcmSamples.length; i++) {
      byteData.setUint16(i * 2, _pcmSamples[i], Endian.little);
    }
    final payload = byteData.buffer.asUint8List();
    _pcmSamples.clear();

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/octet-stream'},
        body: payload,
      ).timeout(const Duration(seconds: 10));

      _postCount++;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final durationSec = payload.length / (16000 * 2);
        Logger.debug('[BaviWebhook] POST #$_postCount OK (${payload.length} bytes, ${durationSec.toStringAsFixed(1)}s PCM16)');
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
