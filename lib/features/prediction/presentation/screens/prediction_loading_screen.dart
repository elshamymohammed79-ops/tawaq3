import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../matchday/presentation/widgets/matchday_header.dart';
import '../../../matchday/presentation/widgets/phone_frame.dart';
import '../models/prediction_view_data.dart';
import '../widgets/prediction_matchup_card.dart';

class PredictionLoadingScreen extends StatelessWidget {
  const PredictionLoadingScreen({super.key, required this.matchup});

  final MatchupViewData matchup;

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      child: Column(
        children: [
          const MatchdayHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PredictionMatchupCard(
                    homeTeam: matchup.homeTeam,
                    awayTeam: matchup.awayTeam,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    constraints: const BoxConstraints(minHeight: 300),
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 30),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _FootballLoader(),
                        const SizedBox(height: 24),
                        Text(
                          'WARMING UP THE MODEL...',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Analysing pre-match data for '
                          '${matchup.homeTeam.name} vs ${matchup.awayTeam.name}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body.copyWith(height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        const _LoadingDots(),
                      ],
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
}

class _FootballLoader extends StatefulWidget {
  const _FootballLoader();

  @override
  State<_FootballLoader> createState() => _FootballLoaderState();
}

class _FootballLoaderState extends State<_FootballLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _controller,
            child: const CircularProgressIndicator(
              strokeWidth: 5,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          const Icon(
            Icons.sports_soccer_rounded,
            color: AppColors.textPrimary,
            size: 38,
          ),
        ],
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final activeDot = (_controller.value * 3).floor().clamp(0, 2);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: index == activeDot ? AppColors.accent : AppColors.border,
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
