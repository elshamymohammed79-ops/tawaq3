import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../matchday/domain/entities/team.dart';
import '../../../matchday/presentation/cubit/matchday_cubit.dart';
import '../../../matchday/presentation/widgets/matchday_header.dart';
import '../../../matchday/presentation/widgets/phone_frame.dart';
import '../models/prediction_view_data.dart';
import '../widgets/prediction_matchup_card.dart';

class PredictionResultScreen extends StatelessWidget {
  const PredictionResultScreen({super.key, required this.viewData});

  final PredictionViewData viewData;

  @override
  Widget build(BuildContext context) {
    final result = viewData.result;
    final homeWin = _percentage(result.homeWinProbability);
    final draw = _percentage(result.drawProbability);
    final awayWin = _percentage(result.awayWinProbability);
    final outcome = _normalizedOutcome(result.predictedOutcome);

    return PhoneFrame(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton(
                    onPressed: () => _backToAnalysis(context),
                    tooltip: 'Back to match analysis',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AI PREDICTION', style: AppTextStyles.eyebrow),
                      const SizedBox(height: 5),
                      Text(
                        'FULL-TIME FORECAST',
                        style: AppTextStyles.display.copyWith(fontSize: 27),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PredictionMatchupCard(
                    homeTeam: viewData.homeTeam,
                    awayTeam: viewData.awayTeam,
                  ),
                  const SizedBox(height: 16),
                  _MostLikelyCard(
                    outcome: outcome,
                    percentage: _outcomePercentage(
                      outcome,
                      homeWin,
                      draw,
                      awayWin,
                    ),
                    description: _outcomeDescription(
                      outcome,
                      viewData.homeTeam,
                      viewData.awayTeam,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProbabilityCard(
                    homeTeam: viewData.homeTeam,
                    awayTeam: viewData.awayTeam,
                    homeWin: homeWin,
                    draw: draw,
                    awayWin: awayWin,
                    outcome: outcome,
                  ),
                  const SizedBox(height: 14),
                  const _ModelDisclaimer(),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => _backToAnalysis(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(
                        color: AppColors.textSecondary.withValues(alpha: 0.75),
                        width: 1.4,
                      ),
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'BACK TO MATCH ANALYSIS',
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const HomeIndicator(),
        ],
      ),
    );
  }

  void _backToAnalysis(BuildContext context) {
    context.read<MatchdayCubit>().reset();
    context.go('/matchday');
  }

  int _percentage(double value) => (value <= 1 ? value * 100 : value).round();

  String _normalizedOutcome(String outcome) {
    final normalized = outcome.trim().toLowerCase().replaceAll('_', ' ');
    return switch (normalized) {
      'home win' => 'HOME WIN',
      'draw' => 'DRAW',
      'away win' => 'AWAY WIN',
      _ => normalized.toUpperCase(),
    };
  }

  int _outcomePercentage(String outcome, int homeWin, int draw, int awayWin) {
    return switch (outcome) {
      'HOME WIN' => homeWin,
      'DRAW' => draw,
      'AWAY WIN' => awayWin,
      _ => homeWin,
    };
  }

  String _outcomeDescription(String outcome, Team homeTeam, Team awayTeam) {
    return switch (outcome) {
      'HOME WIN' => '${homeTeam.name} win at home',
      'DRAW' => 'Match ends level',
      'AWAY WIN' => '${awayTeam.name} win away',
      _ => 'Most likely full-time outcome',
    };
  }
}

class _MostLikelyCard extends StatelessWidget {
  const _MostLikelyCard({
    required this.outcome,
    required this.percentage,
    required this.description,
  });

  final String outcome;
  final int percentage;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MOST LIKELY OUTCOME', style: AppTextStyles.eyebrow),
                const SizedBox(height: 8),
                Text(
                  outcome,
                  style: AppTextStyles.display.copyWith(fontSize: 33),
                ),
                const SizedBox(height: 4),
                Text(description, style: AppTextStyles.body),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$percentage%',
            style: AppTextStyles.display.copyWith(
              fontSize: 55,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProbabilityCard extends StatelessWidget {
  const _ProbabilityCard({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeWin,
    required this.draw,
    required this.awayWin,
    required this.outcome,
  });

  final Team homeTeam;
  final Team awayTeam;
  final int homeWin;
  final int draw;
  final int awayWin;
  final String outcome;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(width: 4, height: 22, color: AppColors.accent),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'WIN PROBABILITY',
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 21),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.textSecondary),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'PLACEHOLDER',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProbabilitySegments(homeWin: homeWin, draw: draw, awayWin: awayWin),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniProbability(label: 'HOME', value: homeWin),
              _MiniProbability(
                label: 'DRAW',
                value: draw,
                color: AppColors.draw,
              ),
              _MiniProbability(
                label: 'AWAY',
                value: awayWin,
                color: AppColors.away,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          _ProbabilityDetail(
            title: 'HOME WIN',
            percent: homeWin,
            description: '${homeTeam.name} win at home',
            color: AppColors.accent,
            isMostLikely: outcome == 'HOME WIN',
          ),
          _ProbabilityDetail(
            title: 'DRAW',
            percent: draw,
            description: 'Match ends level',
            color: AppColors.textSecondary,
            isMostLikely: outcome == 'DRAW',
          ),
          _ProbabilityDetail(
            title: 'AWAY WIN',
            percent: awayWin,
            description: '${awayTeam.name} win away',
            color: AppColors.textSecondary,
            isMostLikely: outcome == 'AWAY WIN',
            last: true,
          ),
        ],
      ),
    );
  }
}

class _ProbabilitySegments extends StatelessWidget {
  const _ProbabilitySegments({
    required this.homeWin,
    required this.draw,
    required this.awayWin,
  });

  final int homeWin;
  final int draw;
  final int awayWin;

  @override
  Widget build(BuildContext context) {
    final total = (homeWin + draw + awayWin).clamp(1, 1000);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 14,
        child: Row(
          children: [
            if (homeWin > 0)
              Expanded(
                flex: homeWin,
                child: Container(color: AppColors.textPrimary),
              ),
            if (draw > 0)
              Expanded(
                flex: draw,
                child: Container(color: AppColors.draw),
              ),
            if (awayWin > 0)
              Expanded(
                flex: awayWin,
                child: Container(color: AppColors.away),
              ),
            if (total == 0) const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

class _MiniProbability extends StatelessWidget {
  const _MiniProbability({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label $value%',
      style: AppTextStyles.eyebrow.copyWith(
        fontSize: 12,
        letterSpacing: 0.8,
        color: color,
      ),
    );
  }
}

class _ProbabilityDetail extends StatelessWidget {
  const _ProbabilityDetail({
    required this.title,
    required this.percent,
    required this.description,
    required this.color,
    required this.isMostLikely,
    this.last = false,
  });

  final String title;
  final int percent;
  final String description;
  final Color color;
  final bool isMostLikely;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 15, bottom: 13),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 20),
                    ),
                    if (isMostLikely)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'MOST LIKELY',
                          style: AppTextStyles.eyebrow.copyWith(
                            color: AppColors.background,
                            fontSize: 9,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: AppTextStyles.display.copyWith(
                  fontSize: 26,
                  color: isMostLikely
                      ? AppColors.accent
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation(
                isMostLikely ? AppColors.accent : color,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(description, style: AppTextStyles.body.copyWith(height: 1.3)),
        ],
      ),
    );
  }
}

class _ModelDisclaimer extends StatelessWidget {
  const _ModelDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Illustrative values only, not real model output. Live '
              'probabilities will come from the configured prediction service.',
              style: AppTextStyles.body.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
