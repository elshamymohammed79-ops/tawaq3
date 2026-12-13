import 'package:equatable/equatable.dart';

class TeamStatistics extends Equatable {
  const TeamStatistics({
    required this.matchesPlayed,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.goalsScored,
    required this.goalsConceded,
    required this.winRate,
  });

  final int matchesPlayed;
  final int wins;
  final int draws;
  final int losses;
  final int goalsScored;
  final int goalsConceded;
  final double winRate;

  @override
  List<Object> get props => [
    matchesPlayed,
    wins,
    draws,
    losses,
    goalsScored,
    goalsConceded,
    winRate,
  ];
}
