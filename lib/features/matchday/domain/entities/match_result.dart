import 'package:equatable/equatable.dart';

class MatchResult extends Equatable {
  const MatchResult({
    required this.homeTeamId,
    required this.awayTeamId,
    required this.homeGoals,
    required this.awayGoals,
    required this.date,
  });

  final String homeTeamId;
  final String awayTeamId;
  final int homeGoals;
  final int awayGoals;
  final DateTime date;

  @override
  List<Object> get props => [
    homeTeamId,
    awayTeamId,
    homeGoals,
    awayGoals,
    date,
  ];
}
