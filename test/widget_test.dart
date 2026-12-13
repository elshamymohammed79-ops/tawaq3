import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_test/flutter_test.dart';

import 'package:tawaq3/core/network/api_exception.dart';
import 'package:tawaq3/core/services/app_toast_service.dart';
import 'package:tawaq3/features/matchday/domain/entities/match_result.dart';
import 'package:tawaq3/features/matchday/domain/entities/team.dart';
import 'package:tawaq3/features/matchday/domain/entities/team_statistics.dart';
import 'package:tawaq3/features/matchday/domain/repositories/matchday_repository.dart';
import 'package:tawaq3/features/matchday/data/repositories/mock_matchday_repository.dart';
import 'package:tawaq3/features/matchday/presentation/cubit/matchday_cubit.dart';
import 'package:tawaq3/features/matchday/presentation/cubit/matchday_state.dart';
import 'package:tawaq3/features/prediction/domain/entities/prediction_result.dart';
import 'package:tawaq3/main.dart';

void main() {
  test(
    'mock repository provides data for selectable teams and predictions',
    () async {
      const repository = MockMatchdayRepository();

      final teams = await repository.getTeams();
      expect(teams, hasLength(20));
      expect(teams.map((team) => team.id), contains('arsenal'));
      expect(teams.map((team) => team.id), contains('liverpool'));

      final stats = await repository.getTeamStatistics('arsenal');
      expect(stats.matchesPlayed, 38);
      expect(stats.wins + stats.draws + stats.losses, 38);

      final recentMatches = await repository.getRecentMatches('arsenal');
      expect(recentMatches, hasLength(5));
      expect(
        recentMatches.every(
          (match) =>
              match.homeTeamId == 'arsenal' || match.awayTeamId == 'arsenal',
        ),
        isTrue,
      );

      final prediction = await repository.predictMatch(
        homeTeamId: 'arsenal',
        awayTeamId: 'liverpool',
      );
      expect(
        prediction.homeWinProbability +
            prediction.drawProbability +
            prediction.awayWinProbability,
        closeTo(1, 0.001),
      );

      final noMeetings = await repository.getHeadToHead(
        homeTeamId: 'arsenal',
        awayTeamId: 'man_city',
      );
      final limitedMeetings = await repository.getHeadToHead(
        homeTeamId: 'arsenal',
        awayTeamId: 'chelsea',
      );
      expect(noMeetings, isEmpty);
      expect(limitedMeetings, hasLength(3));
    },
  );

  test(
    'team selection updates stats, form, and head-to-head results',
    () async {
      final cubit = MatchdayCubit(_FakeRepository());

      await cubit.selectAwayTeam(
        const Team(id: 'liverpool', name: 'Liverpool', shortName: 'LIV'),
      );
      await cubit.selectHomeTeam(
        const Team(id: 'chelsea', name: 'Chelsea', shortName: 'CHE'),
      );

      final state = cubit.state as MatchdayReady;
      expect(state.homeTeam?.id, 'chelsea');
      expect(state.homeStatistics?.wins, 17);
      expect(state.homeForm, ['L', 'W']);
      expect(state.headToHead.homeWins, 1);
      expect(state.headToHead.draws, 1);
      expect(state.headToHead.awayWins, 0);
      await cubit.close();
    },
  );

  testWidgets('matchday starts empty, then shows match analysis sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(matchdayRepository: _FakeRepository()));

    expect(find.text('PICK YOUR FIXTURE'), findsOneWidget);
    expect(find.text('PICK TWO TEAMS TO KICK OFF'), findsOneWidget);
    expect(find.text('FORM GUIDE'), findsNothing);

    await _chooseTeams(tester, 'Arsenal', 'Liverpool');

    expect(find.text('FORM GUIDE'), findsOneWidget);
    expect(find.text('SEASON STATS'), findsOneWidget);
    expect(find.text('HEAD-TO-HEAD'), findsOneWidget);
    expect(find.text('SAMPLE DATA'), findsNothing);
  });

  testWidgets('team picker searches and disables the selected opposite team', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Choose team').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('team-search')),
      'Arsenal',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arsenal').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose team'));
    await tester.pumpAndSettle();
    expect(find.text('20 teams in dataset · sorted A–Z'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('team-search')),
      'Arsenal',
    );
    await tester.pumpAndSettle();
    expect(find.text('OTHER TEAM'), findsOneWidget);
  });

  testWidgets('head-to-head presents limited and empty-data states', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await _chooseTeams(tester, 'Arsenal', 'Chelsea');

    expect(find.text('3 of 5 meetings'), findsOneWidget);
    expect(find.textContaining('only 3 meetings found'), findsOneWidget);

    await tester.tap(find.text('Change team').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('team-search')),
      'Manchester City',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manchester City').last);
    await tester.pumpAndSettle();

    expect(find.text('NO HEAD-TO-HEAD YET'), findsOneWidget);
    expect(
      find.textContaining('Prediction relies on form only.'),
      findsOneWidget,
    );
  });

  testWidgets('prediction flow shows loading and result states', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(matchdayRepository: _FakeRepository()));
    await _chooseTeams(tester, 'Arsenal', 'Liverpool');
    await tester.ensureVisible(find.text('PREDICT MATCH'));
    await tester.tap(find.text('PREDICT MATCH'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('WARMING UP THE MODEL...'), findsOneWidget);
    expect(find.textContaining('Arsenal vs Liverpool'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump();

    expect(find.text('HOME WIN'), findsNWidgets(2));
    expect(find.text('55%'), findsNWidgets(2));
  });

  testWidgets('default app can predict another match after viewing a result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await _chooseTeams(tester, 'Arsenal', 'Liverpool');

    Future<void> predict() async {
      await tester.ensureVisible(find.text('PREDICT MATCH'));
      await tester.tap(find.text('PREDICT MATCH'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump();
    }

    await predict();
    expect(find.text('BACK TO MATCH ANALYSIS'), findsOneWidget);

    await tester.ensureVisible(find.text('BACK TO MATCH ANALYSIS'));
    await tester.tap(find.text('BACK TO MATCH ANALYSIS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PICK TWO TEAMS TO KICK OFF'), findsOneWidget);
    await _chooseTeams(tester, 'Chelsea', 'Manchester City');

    await predict();
    expect(find.text('BACK TO MATCH ANALYSIS'), findsOneWidget);
    expect(find.text('HOME WIN'), findsNWidgets(2));
  });

  testWidgets('prediction flow shows failure when the service is unavailable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(matchdayRepository: _FakeRepository(failPrediction: true)),
    );
    await _chooseTeams(tester, 'Arsenal', 'Liverpool');
    await tester.ensureVisible(find.text('PREDICT MATCH'));
    await tester.tap(find.text('PREDICT MATCH'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();

    expect(find.text('PREDICTION FAILED'), findsOneWidget);
    expect(find.text('Backend unavailable'), findsOneWidget);

    AppToastService.instance.dismissAll(delayForAnimation: false);
    await tester.pump(const Duration(milliseconds: 500));
  });
}

Future<void> _chooseTeams(
  WidgetTester tester,
  String homeTeam,
  String awayTeam,
) async {
  final chooseTeamButtons = find.text('Choose team');
  await tester.tap(chooseTeamButtons.first);
  await tester.pumpAndSettle();
  expect(find.text('TEAM DROPDOWN'), findsOneWidget);
  await tester.enterText(find.byKey(const ValueKey('team-search')), homeTeam);
  await tester.pumpAndSettle();
  await tester.tap(find.text(homeTeam).last);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Choose team'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const ValueKey('team-search')), awayTeam);
  await tester.pumpAndSettle();
  await tester.tap(find.text(awayTeam).last);
  await tester.pumpAndSettle();
}

class _FakeRepository implements MatchdayRepository {
  _FakeRepository({this.failPrediction = false});

  final bool failPrediction;

  @override
  Future<List<Team>> getTeams() async => const [
    Team(id: 'arsenal', name: 'Arsenal', shortName: 'ARS'),
    Team(id: 'liverpool', name: 'Liverpool', shortName: 'LIV'),
    Team(id: 'chelsea', name: 'Chelsea', shortName: 'CHE'),
    Team(id: 'man_city', name: 'Manchester City', shortName: 'MCI'),
  ];

  @override
  Future<TeamStatistics> getTeamStatistics(String teamId) async {
    return TeamStatistics(
      matchesPlayed: 38,
      wins: teamId == 'chelsea' ? 17 : 10,
      draws: 10,
      losses: 18,
      goalsScored: 30,
      goalsConceded: 52,
      winRate: 44,
    );
  }

  @override
  Future<List<MatchResult>> getRecentMatches(String teamId) async => [
    MatchResult(
      homeTeamId: teamId,
      awayTeamId: 'opponent',
      homeGoals: 2,
      awayGoals: 0,
      date: DateTime(2024, 1, 2),
    ),
    MatchResult(
      homeTeamId: 'opponent',
      awayTeamId: teamId,
      homeGoals: 3,
      awayGoals: 1,
      date: DateTime(2024, 1, 1),
    ),
  ];

  @override
  Future<List<MatchResult>> getHeadToHead({
    required String homeTeamId,
    required String awayTeamId,
  }) async => [
    MatchResult(
      homeTeamId: awayTeamId,
      awayTeamId: homeTeamId,
      homeGoals: 0,
      awayGoals: 1,
      date: DateTime(2024, 1, 2),
    ),
    MatchResult(
      homeTeamId: homeTeamId,
      awayTeamId: awayTeamId,
      homeGoals: 0,
      awayGoals: 0,
      date: DateTime(2024, 1, 1),
    ),
  ];

  @override
  Future<PredictionResult> predictMatch({
    required String homeTeamId,
    required String awayTeamId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (failPrediction) throw const ApiException('Backend unavailable');
    return const PredictionResult(
      homeWinProbability: 0.55,
      drawProbability: 0.25,
      awayWinProbability: 0.20,
      predictedOutcome: 'home_win',
    );
  }
}
