import '../../domain/entities/team_statistics.dart';

class TeamStatisticsModel extends TeamStatistics {
  const TeamStatisticsModel({
    required super.matchesPlayed,
    required super.wins,
    required super.draws,
    required super.losses,
    required super.goalsScored,
    required super.goalsConceded,
    required super.winRate,
  });

  factory TeamStatisticsModel.fromJson(Map<String, Object?> json) {
    return TeamStatisticsModel(
      matchesPlayed: _integer(json, 'matches_played'),
      wins: _integer(json, 'wins'),
      draws: _integer(json, 'draws'),
      losses: _integer(json, 'losses'),
      goalsScored: _integer(json, 'goals_scored'),
      goalsConceded: _integer(json, 'goals_conceded'),
      winRate: _number(json, 'win_rate'),
    );
  }

  static int _integer(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Expected integer "$key" in statistics response.');
    }
    return value;
  }

  static double _number(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Expected numeric "$key" in statistics response.');
    }
    return value.toDouble();
  }
}
