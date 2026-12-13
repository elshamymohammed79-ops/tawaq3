class PredictionRequestModel {
  const PredictionRequestModel({
    required this.homeTeamId,
    required this.awayTeamId,
  });

  final String homeTeamId;
  final String awayTeamId;

  Map<String, Object> toJson() => {
    'home_team_id': homeTeamId,
    'away_team_id': awayTeamId,
  };
}
