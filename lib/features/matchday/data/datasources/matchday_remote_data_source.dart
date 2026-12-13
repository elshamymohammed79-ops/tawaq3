import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../prediction/data/models/prediction_request_model.dart';
import '../../../prediction/data/models/prediction_response_model.dart';
import '../models/match_result_model.dart';
import '../models/team_model.dart';
import '../models/team_statistics_model.dart';

class MatchdayRemoteDataSource {
  const MatchdayRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<TeamModel>> getTeams() async {
    final data = await _request(() => _dio.get<Object?>('/teams'));
    if (data is! List<Object?>) {
      throw const FormatException('Expected a list in teams response.');
    }
    return data
        .map((item) => TeamModel.fromJson(_asObjectMap(item, 'team')))
        .toList(growable: false);
  }

  Future<TeamStatisticsModel> getTeamStatistics(String teamId) async {
    final data = await _request(
      () =>
          _dio.get<Object?>('/teams/${Uri.encodeComponent(teamId)}/statistics'),
    );
    return TeamStatisticsModel.fromJson(_asObjectMap(data, 'statistics'));
  }

  Future<List<MatchResultModel>> getRecentMatches(String teamId) async {
    final data = await _request(
      () => _dio.get<Object?>(
        '/teams/${Uri.encodeComponent(teamId)}/matches',
        queryParameters: const {'limit': 5},
      ),
    );
    if (data is! List<Object?>) {
      throw const FormatException(
        'Expected a list in recent matches response.',
      );
    }
    return data
        .map((item) => MatchResultModel.fromJson(_asObjectMap(item, 'match')))
        .toList(growable: false);
  }

  Future<List<MatchResultModel>> getHeadToHead({
    required String homeTeamId,
    required String awayTeamId,
  }) async {
    final data = await _request(
      () => _dio.get<Object?>(
        '/matches/head-to-head',
        queryParameters: {
          'home_team_id': homeTeamId,
          'away_team_id': awayTeamId,
          'limit': 5,
        },
      ),
    );
    if (data is! List<Object?>) {
      throw const FormatException('Expected a list in head-to-head response.');
    }
    return data
        .map((item) => MatchResultModel.fromJson(_asObjectMap(item, 'match')))
        .toList(growable: false);
  }

  Future<PredictionResponseModel> predictMatch({
    required String homeTeamId,
    required String awayTeamId,
  }) async {
    final request = PredictionRequestModel(
      homeTeamId: homeTeamId,
      awayTeamId: awayTeamId,
    );
    final data = await _request(
      () => _dio.post<Object?>('/predictions', data: request.toJson()),
    );
    return PredictionResponseModel.fromJson(_asObjectMap(data, 'prediction'));
  }

  Future<Object?> _request(Future<Response<Object?>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (error) {
      throw ApiException(
        error.response?.statusMessage ??
            error.message ??
            'The matchday service could not be reached.',
        statusCode: error.response?.statusCode,
      );
    }
  }

  Map<String, Object?> _asObjectMap(Object? value, String label) {
    if (value is! Map) {
      throw FormatException('Expected an object in $label response.');
    }
    return Map<String, Object?>.from(value);
  }
}
