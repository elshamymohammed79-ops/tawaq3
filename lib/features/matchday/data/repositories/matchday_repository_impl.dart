import '../../domain/entities/match_result.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';
import '../../domain/repositories/matchday_repository.dart';
import '../../../prediction/domain/entities/prediction_result.dart';
import '../datasources/matchday_remote_data_source.dart';

class MatchdayRepositoryImpl implements MatchdayRepository {
  const MatchdayRepositoryImpl(this._remoteDataSource);

  final MatchdayRemoteDataSource _remoteDataSource;

  @override
  Future<List<Team>> getTeams() => _remoteDataSource.getTeams();

  @override
  Future<TeamStatistics> getTeamStatistics(String teamId) =>
      _remoteDataSource.getTeamStatistics(teamId);

  @override
  Future<List<MatchResult>> getRecentMatches(String teamId) =>
      _remoteDataSource.getRecentMatches(teamId);

  @override
  Future<List<MatchResult>> getHeadToHead({
    required String homeTeamId,
    required String awayTeamId,
  }) => _remoteDataSource.getHeadToHead(
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
  );

  @override
  Future<PredictionResult> predictMatch({
    required String homeTeamId,
    required String awayTeamId,
  }) => _remoteDataSource.predictMatch(
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
  );
}
