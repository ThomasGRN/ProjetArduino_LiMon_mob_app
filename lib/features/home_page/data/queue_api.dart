import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:projet_arduino/features/home_page/mock/i_queue_api.dart';

import 'dto/queue_snapshot_dto.dart';

// TODO : Enlever l'implémentation d' IQueueApi (utile pour le mock)
class QueueApi implements IQueueApi {
  final String baseUrl;
  final String endpoint;
  final http.Client _client;

  QueueApi({required this.baseUrl, required this.endpoint, http.Client? client})
    : _client = client ?? http.Client();

  @override
  Future<List<QueueSnapshotDto>> fetchSnapshots() async {
    final uri = Uri.parse('$baseUrl$endpoint');

    debugPrint('QueueApi: START GET $uri');

    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));

      debugPrint('QueueApi: GOT RESPONSE status=${res.statusCode}');

      final body = res.body;
      debugPrint('QueueApi: body length=${body.length}');

      final headLen = body.length > 500 ? 500 : body.length;
      debugPrint('QueueApi: body head=${body.substring(0, headLen)}');

      if (res.statusCode != 200) {
        debugPrint(
          'QueueApi: HTTP ERROR body head=${body.substring(0, headLen)}',
        );
        throw Exception('HTTP ${res.statusCode}');
      }

      final decoded = jsonDecode(body);
      debugPrint('QueueApi: decoded type=${decoded.runtimeType}');

      if (decoded is! List) {
        throw Exception('JSON inattendu: List attendue');
      }

      final snapshots =
          decoded
              .map((e) => QueueSnapshotDto.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));

      debugPrint('QueueApi: parsed snapshots=${snapshots.length}');
      if (snapshots.isNotEmpty) {
        debugPrint(
          'QueueApi: first=${snapshots.first.receivedAt.toIso8601String()} '
          'last=${snapshots.last.receivedAt.toIso8601String()}',
        );
      }

      debugPrint('QueueApi: END OK');
      return snapshots;
    } on TimeoutException catch (e, st) {
      debugPrint('QueueApi: TIMEOUT $e');
      debugPrint(st.toString());
      rethrow;
    } on SocketException catch (e, st) {
      debugPrint('QueueApi: SOCKET ERROR $e');
      debugPrint(st.toString());
      rethrow;
    } catch (e, st) {
      debugPrint('QueueApi: ERROR $e');
      debugPrint(st.toString());
      rethrow;
    } finally {
      debugPrint('QueueApi: END GET $uri');
    }
  }
}
