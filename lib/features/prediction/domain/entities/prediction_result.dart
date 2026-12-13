import 'package:equatable/equatable.dart';

class PredictionResult extends Equatable {
  const PredictionResult({
    required this.homeWinProbability,
    required this.drawProbability,
    required this.awayWinProbability,
    required this.predictedOutcome,
  });

  final double homeWinProbability;
  final double drawProbability;
  final double awayWinProbability;
  final String predictedOutcome;

  @override
  List<Object> get props => [
    homeWinProbability,
    drawProbability,
    awayWinProbability,
    predictedOutcome,
  ];
}
