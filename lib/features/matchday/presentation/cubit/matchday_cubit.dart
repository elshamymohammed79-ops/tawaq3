import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/head_to_head_summary.dart';
import '../../domain/entities/match_result.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';
import '../../domain/repositories/matchday_repository.dart';
import 'matchday_state.dart';

class MatchdayCubit extends Cubit<MatchdayState> {
  MatchdayCubit(this._repository) : super(_initialState);

  static const _minimumLoadingDuration = Duration(milliseconds: 1200);
  static const _initialState = MatchdayReady(
    homeTeam: null,
    awayTeam: null,
    homeStatistics: null,
    awayStatistics: null,
    homeForm: null,
    awayForm: null,
    headToHead: HeadToHeadSummary(homeWins: 0, draws: 0, awayWins: 0),
  );

  final MatchdayRepository _repository;
  int _selectionGeneration = 0;
  MatchdayReady? _lastPredictionState;

  Future<List<Team>> getTeams() => _repository.getTeams();

  Future<void> selectHomeTeam(Team team) async {
    final current = state;
    if (current is! MatchdayReady || team.id == current.homeTeam?.id) return;
    if (team.id == current.awayTeam?.id) {
      _swap(current);
      return;
    }

    final generation = ++_selectionGeneration;
    final homeTeam = team;
    final awayTeam = current.awayTeam;
    final matchdayData = await _loadTeamData(team, homeTeam, awayTeam);
    if (generation != _selectionGeneration || isClosed) return;
    final latest = state;
    if (latest is! MatchdayReady) return;
    emit(
      latest.copyWith(
        homeTeam: team,
        awayTeam: latest.awayTeam,
        homeStatistics: matchdayData.statistics,
        awayStatistics: latest.awayStatistics,
        homeForm: matchdayData.form,
        awayForm: latest.awayForm,
        headToHead:
            matchdayData.headToHead ??
            const HeadToHeadSummary(homeWins: 0, draws: 0, awayWins: 0),
      ),
    );
  }

  Future<void> selectAwayTeam(Team team) async {
    final current = state;
    if (current is! MatchdayReady || team.id == current.awayTeam?.id) return;
    if (team.id == current.homeTeam?.id) {
      _swap(current);
      return;
    }

    final generation = ++_selectionGeneration;
    final homeTeam = current.homeTeam;
    final awayTeam = team;
    final matchdayData = await _loadTeamData(team, homeTeam, awayTeam);
    if (generation != _selectionGeneration || isClosed) return;
    final latest = state;
    if (latest is! MatchdayReady) return;
    emit(
      latest.copyWith(
        homeTeam: latest.homeTeam,
        awayTeam: team,
        homeStatistics: latest.homeStatistics,
        awayStatistics: matchdayData.statistics,
        homeForm: latest.homeForm,
        awayForm: matchdayData.form,
        headToHead:
            matchdayData.headToHead ??
            const HeadToHeadSummary(homeWins: 0, draws: 0, awayWins: 0),
      ),
    );
  }

  void swapTeams() {
    final current = state;
    if (current is MatchdayReady &&
        current.homeTeam != null &&
        current.awayTeam != null) {
      _swap(current);
    }
  }

  Future<void> predictMatch() async {
    final current = state;
    if (current is! MatchdayReady) return;
    final homeTeam = current.homeTeam;
    final awayTeam = current.awayTeam;
    if (homeTeam == null || awayTeam == null) {
      return;
    }

    _lastPredictionState = current;
    _selectionGeneration++;
    emit(MatchdayLoading(homeTeam: homeTeam, awayTeam: awayTeam));
    final stopwatch = Stopwatch()..start();
    try {
      final result = await _repository.predictMatch(
        homeTeamId: homeTeam.id,
        awayTeamId: awayTeam.id,
      );
      await _finishMinimumLoadingDuration(stopwatch);
      emit(
        MatchdayPredictionSuccess(
          result: result,
          homeTeam: homeTeam,
          awayTeam: awayTeam,
        ),
      );
    } on ApiException catch (error) {
      await _finishMinimumLoadingDuration(stopwatch);
      emit(MatchdayPredictionFailure(error.message));
    } on FormatException catch (error) {
      await _finishMinimumLoadingDuration(stopwatch);
      emit(
        MatchdayPredictionFailure(
          'The prediction response was invalid: ${error.message}',
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      await _finishMinimumLoadingDuration(stopwatch);
      emit(
        const MatchdayPredictionFailure(
          'An unexpected error occurred. Please try again.',
        ),
      );
    }
  }

  void reset() {
    _selectionGeneration++;
    _lastPredictionState = null;
    emit(_initialState);
  }

  void restoreLastFixture() {
    final previous = _lastPredictionState;
    if (previous != null && !isClosed) emit(previous);
  }

  void _swap(MatchdayReady current) {
    final homeTeam = current.homeTeam;
    final awayTeam = current.awayTeam;
    if (homeTeam == null || awayTeam == null) return;
    _selectionGeneration++;
    emit(
      current.copyWith(
        homeTeam: awayTeam,
        awayTeam: homeTeam,
        homeStatistics: current.awayStatistics,
        awayStatistics: current.homeStatistics,
        homeForm: current.awayForm,
        awayForm: current.homeForm,
        headToHead: current.headToHead.reversed(),
      ),
    );
  }

  Future<void> _finishMinimumLoadingDuration(Stopwatch stopwatch) async {
    stopwatch.stop();
    final remaining = _minimumLoadingDuration - stopwatch.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
  }

  Future<_TeamMatchdayData> _loadTeamData(
    Team selectedTeam,
    Team? homeTeam,
    Team? awayTeam,
  ) async {
    final values = await Future.wait<Object>([
      _repository.getTeamStatistics(selectedTeam.id),
      _repository.getRecentMatches(selectedTeam.id),
    ]);

    final statistics = values[0] as TeamStatistics;
    final recentMatches = values[1] as List<MatchResult>;
    List<MatchResult>? headToHeadMatches;
    HeadToHeadSummary? headToHead;
    if (homeTeam != null && awayTeam != null) {
      headToHeadMatches = await _repository.getHeadToHead(
        homeTeamId: homeTeam.id,
        awayTeamId: awayTeam.id,
      );
      headToHead = _summarizeHeadToHead(
        homeTeam.id,
        awayTeam.id,
        headToHeadMatches,
      );
    }
    return _TeamMatchdayData(
      statistics: statistics,
      form: _formForTeam(selectedTeam.id, recentMatches),
      headToHead: headToHead,
    );
  }

  List<String> _formForTeam(String teamId, List<MatchResult> matches) {
    final orderedMatches = List<MatchResult>.of(matches)
      ..sort((first, second) => first.date.compareTo(second.date));
    return orderedMatches
        .map((match) {
          final teamGoals = match.homeTeamId == teamId
              ? match.homeGoals
              : match.awayTeamId == teamId
              ? match.awayGoals
              : throw FormatException(
                  'Recent match response does not include team "$teamId".',
                );
          final opponentGoals = match.homeTeamId == teamId
              ? match.awayGoals
              : match.homeGoals;
          if (teamGoals > opponentGoals) return 'W';
          if (teamGoals == opponentGoals) return 'D';
          return 'L';
        })
        .toList(growable: false);
  }

  HeadToHeadSummary _summarizeHeadToHead(
    String homeTeamId,
    String awayTeamId,
    List<MatchResult> matches,
  ) {
    var homeWins = 0;
    var draws = 0;
    var awayWins = 0;

    for (final match in matches) {
      final homeGoals = match.homeTeamId == homeTeamId
          ? match.homeGoals
          : match.awayTeamId == homeTeamId
          ? match.awayGoals
          : throw FormatException(
              'Head-to-head response does not include home team "$homeTeamId".',
            );
      final awayGoals = match.homeTeamId == awayTeamId
          ? match.homeGoals
          : match.awayTeamId == awayTeamId
          ? match.awayGoals
          : throw FormatException(
              'Head-to-head response does not include away team "$awayTeamId".',
            );
      if (homeGoals > awayGoals) {
        homeWins++;
      } else if (homeGoals == awayGoals) {
        draws++;
      } else {
        awayWins++;
      }
    }

    return HeadToHeadSummary(
      homeWins: homeWins,
      draws: draws,
      awayWins: awayWins,
    );
  }
}

class _TeamMatchdayData {
  const _TeamMatchdayData({
    required this.statistics,
    required this.form,
    required this.headToHead,
  });

  final TeamStatistics statistics;
  final List<String> form;
  final HeadToHeadSummary? headToHead;
}
