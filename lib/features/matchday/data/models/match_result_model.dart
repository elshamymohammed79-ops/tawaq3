import '../../domain/entities/match_result.dart';

class MatchResultModel extends MatchResult {
  const MatchResultModel({
    required super.homeTeamId,
    required super.awayTeamId,
    required super.homeGoals,
    required super.awayGoals,
    required super.date,
  });

  factory MatchResultModel.fromJson(Map<String, Object?> json) {
    final dateValue = json['date'];
    if (dateValue is! String) {
      throw const FormatException('Expected "date" in match response.');
    }

    return MatchResultModel(
      homeTeamId: _string(json, 'home_team_id'),
      awayTeamId: _string(json, 'away_team_id'),
      homeGoals: _integer(json, 'home_goals'),
      awayGoals: _integer(json, 'away_goals'),
      date: DateTime.parse(dateValue),
    );
  }

  static String _string(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Expected non-empty "$key" in match response.');
    }
    return value;
  }

  static int _integer(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Expected integer "$key" in match response.');
    }
    return value;
  }
}
