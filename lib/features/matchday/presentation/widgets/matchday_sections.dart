import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_statistics.dart';
import '../../domain/entities/head_to_head_summary.dart';

class PitchSelectionCard extends StatelessWidget {
  const PitchSelectionCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.onSwap,
    required this.onSelectHome,
    required this.onSelectAway,
  });

  final Team homeTeam;
  final Team awayTeam;
  final VoidCallback onSwap;
  final VoidCallback onSelectHome;
  final VoidCallback onSelectAway;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 246,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.28)),
      ),
      child: CustomPaint(
        painter: _PitchPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _TeamPitchSide(
                      team: homeTeam,
                      isHome: true,
                      onSelect: onSelectHome,
                    ),
                  ),
                  const SizedBox(width: 34),
                  Expanded(
                    child: _TeamPitchSide(
                      team: awayTeam,
                      isHome: false,
                      onSelect: onSelectAway,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton.filled(
                onPressed: onSwap,
                tooltip: 'Swap home and away teams',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                ),
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamPitchSide extends StatelessWidget {
  const _TeamPitchSide({
    required this.team,
    required this.isHome,
    required this.onSelect,
  });

  final Team team;
  final bool isHome;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = isHome ? AppColors.textPrimary : AppColors.away;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            isHome ? 'HOME' : 'AWAY',
            style: TextStyle(
              color: AppColors.background,
              fontFamily: 'Barlow Condensed',
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: accent, width: 2),
          ),
          child: Text(
            team.shortName,
            style: TextStyle(
              color: accent,
              fontFamily: 'Barlow Condensed',
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          team.name.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Barlow Condensed',
            fontSize: 20,
            height: 1,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 7),
        OutlinedButton(
          onPressed: onSelect,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            disabledForegroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: const StadiumBorder(),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Change team', style: TextStyle(fontSize: 11)),
              SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class MatchdaySectionCard extends StatelessWidget {
  const MatchdaySectionCard({
    super.key,
    required this.title,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 19,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
              if (trailing != null)
                Text(
                  trailing!,
                  style: AppTextStyles.body.copyWith(fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class FormGuide extends StatelessWidget {
  const FormGuide({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeForm,
    required this.awayForm,
  });

  final Team homeTeam;
  final Team awayTeam;
  final List<String> homeForm;
  final List<String> awayForm;

  @override
  Widget build(BuildContext context) {
    return MatchdaySectionCard(
      title: 'FORM GUIDE',
      trailing: 'Last 5 · oldest → latest',
      child: Column(
        children: [
          _FormRow(team: homeTeam, form: homeForm),
          const SizedBox(height: 12),
          _FormRow(team: awayTeam, form: awayForm),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.accent, label: 'Win'),
              SizedBox(width: 12),
              _LegendDot(color: AppColors.draw, label: 'Draw'),
              SizedBox(width: 12),
              _LegendDot(color: AppColors.loss, label: 'Loss'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({required this.team, required this.form});

  final Team team;
  final List<String> form;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _TeamMark(team: team),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            team.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyStrong,
          ),
        ),
        for (final result in form) ...[
          const SizedBox(width: 5),
          _ResultTile(result: result),
        ],
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result});

  final String result;

  @override
  Widget build(BuildContext context) {
    final color = switch (result) {
      'W' => AppColors.accent,
      'D' => AppColors.draw,
      _ => AppColors.loss,
    };
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        result,
        style: const TextStyle(
          color: AppColors.background,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.body.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _TeamMark extends StatelessWidget {
  const _TeamMark({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final accent = team.id == 'liverpool'
        ? AppColors.away
        : AppColors.textPrimary;
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: accent, width: 1.4),
      ),
      child: Text(
        team.shortName,
        style: TextStyle(
          color: accent,
          fontFamily: 'Barlow Condensed',
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SeasonStatistics extends StatelessWidget {
  const SeasonStatistics({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeStats,
    required this.awayStats,
  });

  final Team homeTeam;
  final Team awayTeam;
  final TeamStatistics homeStats;
  final TeamStatistics awayStats;

  @override
  Widget build(BuildContext context) {
    return MatchdaySectionCard(
      title: 'SEASON STATS',
      trailing: '${homeStats.matchesPlayed} matches each',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(homeTeam.name.toUpperCase(), style: _teamHeader),
              ),
              Expanded(
                child: Text(
                  awayTeam.name.toUpperCase(),
                  textAlign: TextAlign.right,
                  style: _teamHeader.copyWith(color: AppColors.away),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _StatRow(
            label: 'WINS',
            homeValue: homeStats.wins.toString(),
            awayValue: awayStats.wins.toString(),
            homeRatio: homeStats.wins.toDouble(),
            awayRatio: awayStats.wins.toDouble(),
          ),
          _StatRow(
            label: 'DRAWS',
            homeValue: homeStats.draws.toString(),
            awayValue: awayStats.draws.toString(),
            homeRatio: homeStats.draws.toDouble(),
            awayRatio: awayStats.draws.toDouble(),
          ),
          _StatRow(
            label: 'LOSSES · lower is better',
            homeValue: homeStats.losses.toString(),
            awayValue: awayStats.losses.toString(),
            homeRatio: homeStats.losses.toDouble(),
            awayRatio: awayStats.losses.toDouble(),
          ),
          _StatRow(
            label: 'GOALS SCORED',
            homeValue: homeStats.goalsScored.toString(),
            awayValue: awayStats.goalsScored.toString(),
            homeRatio: homeStats.goalsScored.toDouble(),
            awayRatio: awayStats.goalsScored.toDouble(),
          ),
          _StatRow(
            label: 'GOALS CONCEDED · lower is better',
            homeValue: homeStats.goalsConceded.toString(),
            awayValue: awayStats.goalsConceded.toString(),
            homeRatio: homeStats.goalsConceded.toDouble(),
            awayRatio: awayStats.goalsConceded.toDouble(),
          ),
          _StatRow(
            label: 'WIN RATE',
            homeValue: '${homeStats.winRate.round()}%',
            awayValue: '${awayStats.winRate.round()}%',
            homeRatio: homeStats.winRate,
            awayRatio: awayStats.winRate,
          ),
        ],
      ),
    );
  }
}

const _teamHeader = TextStyle(
  fontFamily: 'Barlow Condensed',
  color: AppColors.textPrimary,
  fontSize: 13,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.6,
);

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.homeValue,
    required this.awayValue,
    required this.homeRatio,
    required this.awayRatio,
  });

  final String label;
  final String homeValue;
  final String awayValue;
  final double homeRatio;
  final double awayRatio;

  @override
  Widget build(BuildContext context) {
    final maxValue = (homeRatio + awayRatio).clamp(1, double.infinity);
    final homeFlex = ((homeRatio / maxValue) * 100).round().clamp(1, 100);
    final awayFlex = ((awayRatio / maxValue) * 100).round().clamp(1, 100);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border, width: 0.6)),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontSize: 10,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  homeValue,
                  style: _statNumber,
                  textAlign: TextAlign.left,
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: homeFlex,
                      child: Container(
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      flex: awayFlex,
                      child: Container(
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.away,
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 42,
                child: Text(
                  awayValue,
                  style: _statNumber,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _statNumber = TextStyle(
  fontFamily: 'Barlow Condensed',
  fontSize: 21,
  fontWeight: FontWeight.w800,
  height: 1,
  color: AppColors.textPrimary,
);

class HeadToHead extends StatelessWidget {
  const HeadToHead({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.summary,
  });

  final Team homeTeam;
  final Team awayTeam;
  final HeadToHeadSummary summary;

  @override
  Widget build(BuildContext context) {
    final meetings = summary.homeWins + summary.draws + summary.awayWins;
    return MatchdaySectionCard(
      title: meetings == 0 ? 'NO PREVIOUS MEETINGS' : 'HEAD-TO-HEAD',
      trailing: meetings > 0 ? '$meetings of 5 meetings' : null,
      child: meetings == 0
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textSecondary.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'NO HEAD-TO-HEAD YET',
                    style: AppTextStyles.sectionTitle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No matches between ${homeTeam.name} and ${awayTeam.name} '
                    'in the dataset. Prediction relies on form only.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(height: 1.4),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      _H2HScore(
                        value: summary.homeWins.toString(),
                        label: '${homeTeam.shortName} WINS',
                        color: AppColors.textPrimary,
                      ),
                      _H2HScore(
                        value: summary.draws.toString(),
                        label: 'DRAWS',
                        color: AppColors.draw,
                      ),
                      _H2HScore(
                        value: summary.awayWins.toString(),
                        label: '${awayTeam.shortName} WINS',
                        color: AppColors.away,
                      ),
                    ],
                  ),
                ),
                if (meetings < 5) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.draw.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.draw.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      'Insufficient data: only $meetings meetings found in the '
                      'dataset. Showing all available matches.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _H2HScore extends StatelessWidget {
  const _H2HScore({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Barlow Condensed',
              fontSize: 26,
              height: 1,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.eyebrow.copyWith(
              fontSize: 9,
              letterSpacing: 0.7,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final field = Rect.fromLTWH(12, 10, size.width - 24, size.height - 20);
    canvas.drawRect(field, paint);
    canvas.drawLine(
      Offset(size.width / 2, field.top),
      Offset(size.width / 2, field.bottom),
      paint,
    );
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 34, paint);
    canvas.drawRect(
      Rect.fromLTWH(field.left, field.top + 52, 28, size.height - 124),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(field.right - 28, field.top + 52, 28, size.height - 124),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) => false;
}
