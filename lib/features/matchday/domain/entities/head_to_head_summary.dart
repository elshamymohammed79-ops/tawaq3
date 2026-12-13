import 'package:equatable/equatable.dart';

class HeadToHeadSummary extends Equatable {
  const HeadToHeadSummary({
    required this.homeWins,
    required this.draws,
    required this.awayWins,
  });

  final int homeWins;
  final int draws;
  final int awayWins;

  HeadToHeadSummary reversed() {
    return HeadToHeadSummary(
      homeWins: awayWins,
      draws: draws,
      awayWins: homeWins,
    );
  }

  @override
  List<Object> get props => [homeWins, draws, awayWins];
}
