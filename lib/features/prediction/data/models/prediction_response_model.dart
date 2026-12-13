import '../../domain/entities/prediction_result.dart';

class PredictionResponseModel extends PredictionResult {
  const PredictionResponseModel({
    required super.homeWinProbability,
    required super.drawProbability,
    required super.awayWinProbability,
    required super.predictedOutcome,
  });

  factory PredictionResponseModel.fromJson(Map<String, Object?> json) {
    return PredictionResponseModel(
      homeWinProbability: _number(json, 'home_win_probability'),
      drawProbability: _number(json, 'draw_probability'),
      awayWinProbability: _number(json, 'away_win_probability'),
      predictedOutcome: _string(json, 'predicted_outcome'),
    );
  }

  static double _number(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Expected numeric "$key" in prediction response.');
    }
    return value.toDouble();
  }

  static String _string(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException(
        'Expected non-empty "$key" in prediction response.',
      );
    }
    return value;
  }
}
