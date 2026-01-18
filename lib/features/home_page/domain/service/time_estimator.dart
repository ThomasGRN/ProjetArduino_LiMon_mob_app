import 'package:projet_arduino/core/constants/app_constants.dart';

class TimeEstimator {
  final int avgServiceSeconds;

  const TimeEstimator({
    this.avgServiceSeconds = AppConstants.AVERAGE_SERVICE_SECONDS,
  });

  int estimatedMinutes({required int peopleNbr}) {
    if (peopleNbr < 0) return -1;

    final totalSeconds = peopleNbr * avgServiceSeconds;
    final estimation = (totalSeconds / 60).ceil();

    return estimation;
  }
}
