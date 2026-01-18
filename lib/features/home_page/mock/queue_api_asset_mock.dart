import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:projet_arduino/features/home_page/data/dto/queue_snapshot_dto.dart';

import 'i_queue_api.dart';

class QueueApiAssetMock implements IQueueApi {
  final String assetPath;

  QueueApiAssetMock({required this.assetPath});

  @override
  Future<List<QueueSnapshotDto>> fetchSnapshots() async {
    debugPrint('MockApi: loading $assetPath');

    final raw = await rootBundle.loadString(assetPath);
    debugPrint('MockApi: raw length=${raw.length}');
    debugPrint(
      'MockApi: head=${raw.substring(0, raw.length > 200 ? 200 : raw.length)}',
    );

    final decoded = jsonDecode(raw);
    debugPrint('MockApi: decoded type=${decoded.runtimeType}');

    if (decoded is! List) {
      throw Exception('Mock JSON must be a List');
    }

    final dtos =
        decoded
            .map((e) => QueueSnapshotDto.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));

    debugPrint('MockApi: parsed dtos=${dtos.length}');
    if (dtos.isNotEmpty) {
      debugPrint(
        'MockApi: first=${dtos.first.receivedAt.toIso8601String()} '
        'last=${dtos.last.receivedAt.toIso8601String()}',
      );
    }

    return dtos;
  }
}
