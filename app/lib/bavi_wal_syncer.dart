import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:opus_dart/opus_dart.dart';

import 'package:omi/bavi_config.dart';
import 'package:omi/utils/logger.dart';

enum WalSyncResult {
  synced, // 200 with offline:true — WAL fully processed
  retryable, // timeout, 5xx, network error — try again next cycle
  corrupted, // empty PCM, >4MB, 400 — terminal failure, skip permanently
}

class BaviWalSyncer {
  /// Decode a WAL file (length-prefixed Opus frames) to PCM16 and POST to the
  /// Bavi offline webhook endpoint.
  ///
  /// WAL binary format: [u32_le frame_length][opus_packet] repeating.
  static Future<WalSyncResult> syncWalFile(File file, int timerStart) async {
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return WalSyncResult.corrupted;

    // Parse length-prefixed Opus frames
    final frames = _parseLengthPrefixedFrames(bytes);
    if (frames.isEmpty) return WalSyncResult.corrupted;

    final decoder = SimpleOpusDecoder(sampleRate: 16000, channels: 1);
    try {
      final pcmSamples = <int>[];
      for (final frame in frames) {
        try {
          pcmSamples.addAll(decoder.decode(input: Uint8List.fromList(frame)));
        } catch (_) {
          // Skip corrupt Opus frames without discarding entire WAL
        }
      }
      if (pcmSamples.isEmpty) return WalSyncResult.corrupted;

      // Convert signed Int16 samples to little-endian byte pairs
      final int16Data = Int16List.fromList(pcmSamples);
      final payload = Uint8List.view(int16Data.buffer);

      if (payload.length > 4 * 1024 * 1024) {
        Logger.debug('[BaviWalSync] payload ${payload.length} bytes exceeds 4MB, marking corrupted');
        return WalSyncResult.corrupted;
      }

      final url = '$baviWebhookUrl/audio/offline/$baviWebhookSecret'
          '?encoding=pcm16&sample_rate=16000&uid=pendant'
          '&captured_at=$timerStart';

      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/octet-stream'},
            body: payload,
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 400) return WalSyncResult.corrupted;
      if (response.statusCode == 404) return WalSyncResult.retryable;
      if (response.statusCode >= 500) return WalSyncResult.retryable;
      if (response.statusCode != 200) return WalSyncResult.retryable;

      try {
        final body = jsonDecode(response.body);
        return body['offline'] == true
            ? WalSyncResult.synced
            : WalSyncResult.retryable;
      } catch (_) {
        return WalSyncResult.retryable;
      }
    } on TimeoutException {
      return WalSyncResult.retryable;
    } catch (e) {
      // Redact URL (contains secret) — log only context
      Logger.debug('[BaviWalSync] error syncing WAL (timerStart=$timerStart): ${e.runtimeType}');
      return WalSyncResult.retryable;
    } finally {
      decoder.destroy();
    }
  }

  /// Parse length-prefixed binary frames: [4-byte LE uint32 length][payload] repeating.
  /// Same format as audio_player_utils.dart parseLengthPrefixedFrames, inlined to
  /// avoid import dependency on UI utils.
  static List<Uint8List> _parseLengthPrefixedFrames(Uint8List data) {
    List<Uint8List> frames = [];
    int offset = 0;

    while (offset < data.length - 4) {
      final length = ByteData.sublistView(data, offset, offset + 4).getUint32(0, Endian.little);
      offset += 4;

      if (offset + length > data.length) break;

      frames.add(data.sublist(offset, offset + length));
      offset += length;
    }

    return frames;
  }
}
