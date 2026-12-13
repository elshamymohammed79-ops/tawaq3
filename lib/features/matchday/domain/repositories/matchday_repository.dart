import '../../../prediction/domain/entities/prediction_result.dart';
import '../entities/match_result.dart';
import '../entities/team.dart';
import '../entities/team_statistics.dart';

abstract interface class MatchdayRepository {
  Future<List<Team>> getTeams();

  Future<TeamStatistics> getTeamStatistics(String teamId);

  Future<List<MatchResult>> getRecentMatches(String teamId);

  Future<List<MatchResult>> getHeadToHead({
    required String homeTeamId,
    required String awayTeamId,
  });

  Future<PredictionResult> predictMatch({
    required String homeTeamId,
    required String awayTeamId,
  });
}
