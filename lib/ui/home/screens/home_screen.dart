import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/di.dart';
import '/ui/shared/common_error.dart';
import '/ui/home/state/home_bloc.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/shared/common_loading.dart';
import '/ui/shared/common_no_data.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/state/home_event.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/screens/game_screen.dart';
import '/ui/home/widgets/play_button.dart';
import '/ui/home/widgets/categories_info.dart';
import '/ui/home/widgets/category_grid_view.dart';
import '/ui/game/screens/game_control_screen.dart';
import '/core/storage/shared_preferences_module.dart';
import '/app/associations/domain/repositories/associations_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    final bloc = context.read<HomeBloc>();
    bloc.add(FetchCategories());
    super.initState();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              const SizedBox(height: 50),
              PlayButton(onTap: _startGame),
              const SizedBox(height: 30),

              CategoriesInfo(),
              const SizedBox(height: 10),
              //
              BlocBuilder<HomeBloc, HomeState>(
                builder: (_, state) {
                  if (state is CategoryLoading) {
                    return CommonLoading();
                  }
                  if (state is CategoryError) {
                    return CommonError(failure: state.failure);
                  }
                  if (state is CategoryLoaded && state.categories.isNotEmpty) {
                    return CategoryGridView(categories: state.categories);
                  }
                  return CommonNoData();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startGame() {
    final homeBloc = context.read<HomeBloc>();
    if (homeBloc.state is! CategoryLoaded) return;

    final state = homeBloc.state as CategoryLoaded;
    final selectedCategories = state.categories.where((e) => e.isSelected);

    final sharedPreferences = getIt<SharedPreferencesService>();

    context.nav.push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => GameBloc(
            sharedPreferences.userUuid,
            selectedCategories.map((category) {
              return category.id;
            }).toList(),
            getIt<AssociationsRepository>(),
          ),
          child: GameControlScreen(
            useTilt: sharedPreferences.useTilt,
            child: GameScreen(),
          ),
        ),
      ),
    );
  }
}
