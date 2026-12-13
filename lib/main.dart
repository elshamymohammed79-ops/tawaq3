import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import 'core/config/api_config.dart';
import 'core/network/dio_client.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/matchday/data/datasources/matchday_remote_data_source.dart';
import 'features/matchday/data/repositories/mock_matchday_repository.dart';
import 'features/matchday/data/repositories/matchday_repository_impl.dart';
import 'features/matchday/domain/repositories/matchday_repository.dart';
import 'features/matchday/presentation/cubit/matchday_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.matchdayRepository});

  final MatchdayRepository? matchdayRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final MatchdayRepository _repository =
      widget.matchdayRepository ?? _createRepository();
  late final GoRouter _router = AppRouter.create();

  MatchdayRepository _createRepository() {
    if (ApiConfig.useMockData) return const MockMatchdayRepository();
    return MatchdayRepositoryImpl(MatchdayRemoteDataSource(DioClient.create()));
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: BlocProvider(
        create: (_) => MatchdayCubit(_repository),
        child: MaterialApp.router(
          title: 'Tawaq3',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          routerConfig: _router,
        ),
      ),
    );
  }
}
