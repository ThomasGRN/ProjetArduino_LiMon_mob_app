import 'package:flutter/material.dart';
import 'package:projet_arduino/core/constants/app_constants.dart';
import 'package:projet_arduino/core/widgets/oval_container.dart';
import 'package:projet_arduino/core/widgets/queue_histogram.dart';
import 'package:projet_arduino/features/home_page/data/queue_api.dart';
import 'package:projet_arduino/features/home_page/data/queue_repository.dart';
import 'package:projet_arduino/features/home_page/domain/entity/queue_snapshot.dart';
import 'package:projet_arduino/features/home_page/domain/service/time_estimator.dart';
import 'package:projet_arduino/features/home_page/mock/queue_api_asset_mock.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final QueueRepository _repo;
  late final Stream<List<QueueSnapshot>> _snapshots$;

  final TimeEstimator _estimator = const TimeEstimator();

  bool _hasEverReceivedNonEmpty = false;

  @override
  void initState() {
    super.initState();

    //TODO : Décommenter
    _repo = QueueRepository(
      api: QueueApi(
        baseUrl: AppConstants.SERVER_URL,
        endpoint: AppConstants.SERVER_ENDPOINT,
      ),
    );

    // +++++++++++++++++++++ MOCK
    //   _repo = QueueRepository(
    //     api: QueueApiAssetMock(
    //       //assetPath: 'lib/core/assets/mocks/queue_snapshots.json',
    //       assetPath: 'lib/core/assets/mocks/queue_snapshots_2.json',
    //     ),
    //   );

    //   _snapshots$ = _repo.watchSnapshots();
    // +++++++++++++++++++++
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.SCAFFOLD_VERTICAL_PADDING,
          horizontal: AppConstants.SCAFFOLD_HORIZONTAL_PADDING,
        ),
        child: StreamBuilder<List<QueueSnapshot>>(
          stream: _snapshots$,
          builder: (context, snapshot) {
            debugPrint(
              'SB state=${snapshot.connectionState} '
              'hasData=${snapshot.hasData} hasError=${snapshot.hasError}',
            );

            if (snapshot.hasError) {
              debugPrint('SB error=${snapshot.error}');
              return Center(
                child: Text(
                  'Erreur: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final history = snapshot.data ?? const <QueueSnapshot>[];
            //TODO: ENLEVER
            debugPrint(
              'UI: history len=${history.length} '
              'last=${history.isEmpty ? "-" : history.last.receivedAt.toIso8601String()}',
            );

            if (!_hasEverReceivedNonEmpty) {
              if (history.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              _hasEverReceivedNonEmpty = true;
            }

            if (history.isEmpty) {
              return const SizedBox.shrink();
            }

            final latestPeople = history.last.peopleNbr;
            final minutes = _estimator.estimatedMinutes(
              peopleNbr: latestPeople,
            );

            return SizedBox.expand(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Nombre de personnes dans la queue :"),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.center,
                    child: OvalContainer(peopleNbr: latestPeople),
                  ),
                  const SizedBox(height: 16),
                  Text("Estimation du temps : $minutes min"),
                  const SizedBox(height: 40),
                  Expanded(child: QueueHistogramLast2h(snapshots: history)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
