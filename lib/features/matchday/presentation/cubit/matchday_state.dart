import 'package:equatable/equatable.dart';

import '../../domain/entities/head_to_head_summary.dart';
import '../../../prediction/domain/entities/prediction_result.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';

sealed class MatchdayState extends Equatable {
  const MatchdayState();

  @override
  List<Object?> get props => const [];
}

class MatchdayReady extends MatchdayState {
  const MatchdayReady({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeStatistics,
    required this.awayStatistics,
    required this.homeForm,
    required this.awayForm,
    required this.headToHead,
  });

  final Team? homeTeam;
  final Team? awayTeam;
  final TeamStatistics? homeStatistics;
  final TeamStatistics? awayStatistics;
  final List<String>? homeForm;
  final List<String>? awayForm;
  final HeadToHeadSummary headToHead;

  MatchdayReady copyWith({
    required Team? homeTeam,
    required Team? awayTeam,
    required TeamStatistics? homeStatistics,
    required TeamStatistics? awayStatistics,
    required List<String>? homeForm,
    required List<String>? awayForm,
    required HeadToHeadSummary headToHead,
  }) {
    return MatchdayReady(
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      homeStatistics: homeStatistics,
      awayStatistics: awayStatistics,
      homeForm: homeForm,
      awayForm: awayForm,
      headToHead: headToHead,
    );
  }

  @override
  List<Object?> get props => [
    homeTeam,
    awayTeam,
    homeStatistics,
    awayStatistics,
    homeForm,
    awayForm,
    headToHead,
  ];
}

class MatchdayLoading extends MatchdayState {
  const MatchdayLoading({required this.homeTeam, required this.awayTeam});

  final Team homeTeam;
  final Team awayTeam;

  @override
  List<Object> get props => [homeTeam, awayTeam];
}

class MatchdayPredictionSuccess extends MatchdayState {
  const MatchdayPredictionSuccess({
    required this.result,
    required this.homeTeam,
    required this.awayTeam,
  });

  final PredictionResult result;
  final Team homeTeam;
  final Team awayTeam;

  @override
  List<Object> get props => [result, homeTeam, awayTeam];
}

class MatchdayPredictionFailure extends MatchdayState {
  const MatchdayPredictionFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
