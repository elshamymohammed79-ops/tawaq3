import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/matchday/presentation/screens/matchday_screen.dart';
import '../../features/prediction/presentation/screens/prediction_failed_screen.dart';
import '../../features/prediction/presentation/screens/prediction_loading_screen.dart';
import '../../features/prediction/presentation/screens/prediction_result_screen.dart';
import '../../features/prediction/presentation/models/prediction_view_data.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter create() => GoRouter(
    initialLocation: '/matchday',
    routes: [
      GoRoute(
        path: '/matchday',
        builder: (context, state) => const MatchdayScreen(),
      ),
      GoRoute(
        path: '/prediction/loading',
        pageBuilder: (context, state) {
          final matchup = state.extra;
          if (matchup is! MatchupViewData) {
            throw StateError(
              'Match details are required to show the loading screen.',
            );
          }
          return _fadePage(state, PredictionLoadingScreen(matchup: matchup));
        },
      ),
      GoRoute(
        path: '/prediction/result',
        pageBuilder: (context, state) {
          final viewData = state.extra;
          if (viewData is! PredictionViewData) {
            throw StateError(
              'Prediction details are required to show the result screen.',
            );
          }
          return _fadePage(state, PredictionResultScreen(viewData: viewData));
        },
      ),
      GoRoute(
        path: '/prediction/failed',
        pageBuilder: (context, state) {
          final message = state.extra;
          if (message is! String || message.isEmpty) {
            throw StateError(
              'An error message is required to show the failure screen.',
            );
          }
          return _fadePage(state, PredictionFailedScreen(message: message));
        },
      ),
    ],
  );

  static CustomTransitionPage<void> _fadePage(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }
}
