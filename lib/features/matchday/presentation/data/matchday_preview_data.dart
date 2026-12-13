import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';
import '../../domain/entities/head_to_head_summary.dart';

class MatchdayPreviewData {
  const MatchdayPreviewData._();

  static const homeTeam = Team(
    id: 'arsenal',
    name: 'Arsenal',
    shortName: 'ARS',
  );
  static const awayTeam = Team(
    id: 'liverpool',
    name: 'Liverpool',
    shortName: 'LIV',
  );

  static const arsenalStatistics = TeamStatistics(
    matchesPlayed: 38,
    wins: 10,
    draws: 10,
    losses: 18,
    goalsScored: 30,
    goalsConceded: 52,
    winRate: 26,
  );

  static const liverpoolStatistics = TeamStatistics(
    matchesPlayed: 38,
    wins: 8,
    draws: 8,
    losses: 22,
    goalsScored: 32,
    goalsConceded: 53,
    winRate: 21,
  );

  static const arsenalForm = ['L', 'L', 'D', 'W', 'D'];
  static const liverpoolForm = ['W', 'L', 'L', 'L', 'L'];
  static const headToHead = HeadToHeadSummary(
    homeWins: 2,
    draws: 1,
    awayWins: 2,
  );
}
