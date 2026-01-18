import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:projet_arduino/features/home_page/domain/entity/queue_snapshot.dart';
import 'package:projet_arduino/features/home_page/mock/i_queue_api.dart';

class QueueRepository {
  // TODO : changer IQueueApi en QueueApi si on ne veux plus de mock du tout
  final IQueueApi api;

  QueueRepository({required this.api});

  List<QueueSnapshot>? _lastGood;

  Stream<List<QueueSnapshot>> watchSnapshots({
    Duration period = const Duration(seconds: 30),
    Duration window = const Duration(hours: 2),
  }) async* {
    while (true) {
      debugPrint('QueueRepo: tick -> calling api.fetchSnapshots()');
      try {
        final dtos = await api.fetchSnapshots();

        final all =
            dtos
                .map(
                  (d) => QueueSnapshot(
                    peopleNbr: d.peopleNbr,
                    receivedAt: d.receivedAt,
                  ),
                )
                .toList()
              ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));

        if (all.isEmpty) {
          yield const <QueueSnapshot>[];
          await Future.delayed(period);
          continue;
        }

        final end = all.last.receivedAt;
        final start = end.subtract(const Duration(hours: 2));

        final history = all
            .where(
              (s) =>
                  !s.receivedAt.isBefore(start) && !s.receivedAt.isAfter(end),
            )
            .toList();

        yield history;
      } catch (e, st) {
        dev.log('FAIL: $e', name: 'QueueRepo', error: e, stackTrace: st);

        if (_lastGood != null) {
          yield _lastGood!;
        } else {
          yield const <QueueSnapshot>[];
        }
      }

      await Future.delayed(period);
    }
  }
}
