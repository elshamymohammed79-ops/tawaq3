import '../../domain/entities/prediction_result.dart';
import '../../../matchday/domain/entities/team.dart';

class PredictionViewData {
  const PredictionViewData({
    required this.result,
    required this.homeTeam,
    required this.awayTeam,
  });

  final PredictionResult result;
  final Team homeTeam;
  final Team awayTeam;
}

class MatchupViewData {
  const MatchupViewData({required this.homeTeam, required this.awayTeam});

  final Team homeTeam;
  final Team awayTeam;
}
