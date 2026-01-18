import 'dart:io';

class QueueSnapshotDto {
  final int peopleNbr;
  final DateTime receivedAt;

  QueueSnapshotDto({required this.peopleNbr, required this.receivedAt});

  factory QueueSnapshotDto.fromJson(Map<String, dynamic> json) {
    final people = (json['people'] as num?)?.toInt() ?? 0;

    final rawDate = json['receivedAt'] as String;
    final dt = HttpDate.parse(rawDate);

    return QueueSnapshotDto(peopleNbr: people, receivedAt: dt);
  }
}
