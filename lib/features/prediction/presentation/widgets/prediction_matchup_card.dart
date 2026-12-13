import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../matchday/domain/entities/team.dart';

class PredictionMatchupCard extends StatelessWidget {
  const PredictionMatchupCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
  });

  final Team homeTeam;
  final Team awayTeam;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              child: Row(
                children: [
                  _TeamBadge(team: homeTeam),
                  const SizedBox(width: 10),
                  Expanded(child: _TeamName(team: homeTeam, alignRight: false)),
                  Container(
                    width: 40,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.textPrimary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'VS',
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: AppColors.background,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(child: _TeamName(team: awayTeam, alignRight: true)),
                  const SizedBox(width: 10),
                  _TeamBadge(team: awayTeam, away: true),
                ],
              ),
            ),
            Container(
              color: AppColors.surfaceRaised,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('HOME', style: _caption),
                  Text('PRE-MATCH MODEL', style: _caption),
                  Text('AWAY', style: _caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({required this.team, this.away = false});

  final Team team;
  final bool away;

  @override
  Widget build(BuildContext context) {
    final color = away ? AppColors.away : AppColors.textPrimary;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        team.shortName,
        style: TextStyle(
          fontFamily: 'Barlow Condensed',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _TeamName extends StatelessWidget {
  const _TeamName({required this.team, required this.alignRight});

  final Team team;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: alignRight
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            team.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sectionTitle.copyWith(fontSize: 27),
          ),
          Text(
            team.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

const _caption = TextStyle(
  fontFamily: 'Barlow Condensed',
  color: AppColors.textSecondary,
  fontSize: 11,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.4,
);
