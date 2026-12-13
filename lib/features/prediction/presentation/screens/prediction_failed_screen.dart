import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../matchday/presentation/cubit/matchday_cubit.dart';
import '../../../matchday/presentation/widgets/matchday_header.dart';
import '../../../matchday/presentation/widgets/phone_frame.dart';

class PredictionFailedScreen extends StatelessWidget {
  const PredictionFailedScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PhoneFrame(
      child: Column(
        children: [
          const MatchdayHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.loss.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.loss,
                        size: 34,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'PREDICTION FAILED',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () {
                          final cubit = context.read<MatchdayCubit>();
                          cubit.restoreLastFixture();
                          context.go('/matchday');
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            cubit.predictMatch();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                        ),
                        child: const Text('TRY AGAIN'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const HomeIndicator(),
        ],
      ),
    );
  }
}
