import 'package:projet_arduino/features/home_page/data/dto/queue_snapshot_dto.dart';

abstract class IQueueApi {
  Future<List<QueueSnapshotDto>> fetchSnapshots();
}
