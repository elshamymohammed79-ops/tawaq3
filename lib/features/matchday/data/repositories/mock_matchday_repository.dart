import '../../../prediction/domain/entities/prediction_result.dart';
import '../../domain/entities/match_result.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';
import '../../domain/repositories/matchday_repository.dart';

class MockMatchdayRepository implements MatchdayRepository {
  const MockMatchdayRepository();

  static const _teams = [
    Team(id: 'arsenal', name: 'Arsenal', shortName: 'ARS'),
    Team(id: 'aston_villa', name: 'Aston Villa', shortName: 'AVL'),
    Team(id: 'bournemouth', name: 'Bournemouth', shortName: 'BOU'),
    Team(id: 'brentford', name: 'Brentford', shortName: 'BRE'),
    Team(id: 'burnley', name: 'Burnley', shortName: 'BUR'),
    Team(id: 'brighton', name: 'Brighton', shortName: 'BHA'),
    Team(id: 'chelsea', name: 'Chelsea', shortName: 'CHE'),
    Team(id: 'crystal_palace', name: 'Crystal Palace', shortName: 'CRY'),
    Team(id: 'everton', name: 'Everton', shortName: 'EVE'),
    Team(id: 'fulham', name: 'Fulham', shortName: 'FUL'),
    Team(id: 'liverpool', name: 'Liverpool', shortName: 'LIV'),
    Team(id: 'luton', name: 'Luton Town', shortName: 'LUT'),
    Team(id: 'man_united', name: 'Manchester United', shortName: 'MUN'),
    Team(id: 'man_city', name: 'Manchester City', shortName: 'MCI'),
    Team(id: 'newcastle', name: 'Newcastle United', shortName: 'NEW'),
    Team(id: 'nottingham_forest', name: 'Nottingham Forest', shortName: 'NFO'),
    Team(id: 'sheffield_united', name: 'Sheffield United', shortName: 'SHU'),
    Team(id: 'tottenham', name: 'Tottenham Hotspur', shortName: 'TOT'),
    Team(id: 'west_ham', name: 'West Ham United', shortName: 'WHU'),
    Team(id: 'wolves', name: 'Wolverhampton Wanderers', shortName: 'WOL'),
  ];

  static const _records = {
    'arsenal': (wins: 10, draws: 10, losses: 18, scored: 30, conceded: 52),
    'aston_villa': (wins: 20, draws: 8, losses: 10, scored: 76, conceded: 61),
    'bournemouth': (wins: 13, draws: 9, losses: 16, scored: 54, conceded: 67),
    'brentford': (wins: 10, draws: 9, losses: 19, scored: 56, conceded: 65),
    'burnley': (wins: 5, draws: 9, losses: 24, scored: 41, conceded: 78),
    'brighton': (wins: 12, draws: 12, losses: 14, scored: 55, conceded: 62),
    'chelsea': (wins: 18, draws: 9, losses: 11, scored: 77, conceded: 63),
    'crystal_palace': (
      wins: 11,
      draws: 10,
      losses: 17,
      scored: 40,
      conceded: 51,
    ),
    'everton': (wins: 13, draws: 9, losses: 16, scored: 40, conceded: 51),
    'fulham': (wins: 13, draws: 8, losses: 17, scored: 55, conceded: 61),
    'liverpool': (wins: 8, draws: 8, losses: 22, scored: 32, conceded: 53),
    'luton': (wins: 6, draws: 8, losses: 24, scored: 52, conceded: 85),
    'man_united': (wins: 18, draws: 6, losses: 14, scored: 57, conceded: 58),
    'man_city': (wins: 28, draws: 7, losses: 3, scored: 96, conceded: 34),
    'newcastle': (wins: 18, draws: 6, losses: 14, scored: 85, conceded: 62),
    'nottingham_forest': (
      wins: 9,
      draws: 9,
      losses: 20,
      scored: 49,
      conceded: 67,
    ),
    'sheffield_united': (
      wins: 3,
      draws: 7,
      losses: 28,
      scored: 35,
      conceded: 104,
    ),
    'tottenham': (wins: 20, draws: 6, losses: 12, scored: 74, conceded: 61),
    'west_ham': (wins: 14, draws: 10, losses: 14, scored: 60, conceded: 74),
    'wolves': (wins: 13, draws: 7, losses: 18, scored: 50, conceded: 65),
  };

  static const _forms = {
    'arsenal': ['L', 'L', 'D', 'W', 'D'],
    'aston_villa': ['W', 'W', 'L', 'D', 'W'],
    'bournemouth': ['L', 'W', 'D', 'W', 'L'],
    'brentford': ['D', 'L', 'W', 'L', 'D'],
    'burnley': ['L', 'D', 'L', 'W', 'L'],
    'brighton': ['W', 'D', 'L', 'D', 'W'],
    'chelsea': ['L', 'W', 'D', 'W', 'W'],
    'crystal_palace': ['D', 'W', 'L', 'D', 'W'],
    'everton': ['W', 'L', 'D', 'W', 'D'],
    'fulham': ['L', 'W', 'W', 'D', 'L'],
    'liverpool': ['W', 'L', 'L', 'L', 'L'],
    'luton': ['L', 'D', 'W', 'L', 'L'],
    'man_united': ['L', 'W', 'D', 'L', 'W'],
    'man_city': ['W', 'W', 'W', 'D', 'W'],
    'newcastle': ['W', 'L', 'W', 'W', 'D'],
    'nottingham_forest': ['D', 'L', 'W', 'D', 'L'],
    'sheffield_united': ['L', 'L', 'D', 'L', 'L'],
    'tottenham': ['W', 'L', 'W', 'D', 'L'],
    'west_ham': ['W', 'D', 'L', 'W', 'D'],
    'wolves': ['D', 'W', 'L', 'W', 'L'],
  };

  @override
  Future<List<Team>> getTeams() async => List.unmodifiable(_teams);

  @override
  Future<TeamStatistics> getTeamStatistics(String teamId) async {
    final record = _recordFor(teamId);
    return TeamStatistics(
      matchesPlayed: 38,
      wins: record.wins,
      draws: record.draws,
      losses: record.losses,
      goalsScored: record.scored,
      goalsConceded: record.conceded,
      winRate: record.wins / 38 * 100,
    );
  }

  @override
  Future<List<MatchResult>> getRecentMatches(String teamId) async {
    final form = _forms[teamId];
    if (form == null) {
      _recordFor(teamId);
      throw StateError('No mock form configured for team "$teamId".');
    }
    final opponentId = _teams.firstWhere((team) => team.id != teamId).id;

    return List.generate(form.length, (index) {
      final result = form[index];
      final date = DateTime(2026, 1, index + 1);
      if (result == 'W') {
        return MatchResult(
          homeTeamId: teamId,
          awayTeamId: opponentId,
          homeGoals: 2,
          awayGoals: 0,
          date: date,
        );
      }
      if (result == 'D') {
        return MatchResult(
          homeTeamId: teamId,
          awayTeamId: opponentId,
          homeGoals: 1,
          awayGoals: 1,
          date: date,
        );
      }
      return MatchResult(
        homeTeamId: opponentId,
        awayTeamId: teamId,
        homeGoals: 2,
        awayGoals: 0,
        date: date,
      );
    }, growable: false);
  }

  @override
  Future<List<MatchResult>> getHeadToHead({
    required String homeTeamId,
    required String awayTeamId,
  }) async {
    _recordFor(homeTeamId);
    _recordFor(awayTeamId);
    final pair = {homeTeamId, awayTeamId};
    final meetingCount = pair.containsAll({'arsenal', 'man_city'})
        ? 0
        : pair.containsAll({'arsenal', 'chelsea'})
        ? 3
        : 5;
    return List.generate(meetingCount, (index) {
      final homeGoals = switch (index) {
        0 || 3 => 2,
        1 => 1,
        _ => 0,
      };
      final awayGoals = switch (index) {
        0 || 3 => 0,
        1 => 1,
        _ => 1,
      };
      return MatchResult(
        homeTeamId: homeTeamId,
        awayTeamId: awayTeamId,
        homeGoals: homeGoals,
        awayGoals: awayGoals,
        date: DateTime(2025, 1, index + 1),
      );
    }, growable: false);
  }

  @override
  Future<PredictionResult> predictMatch({
    required String homeTeamId,
    required String awayTeamId,
  }) async {
    _recordFor(homeTeamId);
    _recordFor(awayTeamId);
    return const PredictionResult(
      homeWinProbability: 0.55,
      drawProbability: 0.25,
      awayWinProbability: 0.20,
      predictedOutcome: 'home_win',
    );
  }

  ({int wins, int draws, int losses, int scored, int conceded}) _recordFor(
    String teamId,
  ) {
    final record = _records[teamId];
    if (record == null) {
      throw StateError('No mock data configured for team "$teamId".');
    }
    return record;
  }
}
