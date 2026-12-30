@Tags(['dst'])
library;

import 'package:test/test.dart';

import '../integration/test_tools/client_session.dart';
import 'framework/dst_random.dart';
import 'framework/dst_runner.dart';

/// Deterministic simulation of a server that syncs with apps on older versions
/// of the application, which update while the simulation runs.
///
/// The versions are random subsets of the current schema that the server
/// accepts. An app must show what the server has before its update, except for
/// what its version lacks, and everything after it.
void main() {
  initTestClientSession();

  final config = DstConfig.fromEnvironment();

  group('Given a server and apps on older versions that it accepts,', () {
    // Named by position rather than by seed; see dst_cross_space_test.dart.
    for (final (index, seed) in config.seeds.indexed) {
      test(
        'when simulation $index updates the apps between random operations and deliveries, '
        'then each app agrees with the server before and after its update.',
        () async {
          final report = await runWithSeedReported(
            index: index,
            seed: seed,
            rounds: config.rounds,
            profile: config.profile,
            graphWidth: config.graphWidth,
            delivery: config.delivery,
            run: () => runDstSimulation(
              seed: seed,
              rounds: config.rounds,
              profile: config.profile,
              graphWidth: config.graphWidth,
              delivery: config.delivery,
              topology: DstTopology.olderApps,
            ),
          );

          expect(
            report.merges,
            greaterThan(0),
            reason: 'seed $seed exercised no merges: $report',
          );
        },
      );
    }
  });
}
