import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/core/gen/assets.gen.dart';
import '/ui/shared/common_error.dart';
import '/ui/shared/common_button.dart';
import '/ui/shared/common_loading.dart';
import '/ui/home/state/home_bloc.dart';
import '/ui/game/state/game_bloc.dart';
import '/core/config/app_behavior_config.dart';
import '/ui/shared/common_no_data.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/state/home_event.dart';
import '/core/extensions/extensions.dart';
import '/ui/home/widgets/play_button.dart';
import '/ui/shared/common_bottom_sheet.dart';
import '/core/config/dependencies_config.dart';
import '/ui/home/screens/settings_screen.dart';
import '/ui/home/widgets/categories_info.dart';
import '/ui/home/widgets/category_grid_view.dart';
import '/ui/home/screens/information_screen.dart';
import '/ui/game/screens/game_active_screen.dart';
import '/ui/game/screens/game_control_screen.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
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
    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xffead39d),
        body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage(Assets.images.background.path),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => context.nav.push(
                        MaterialPageRoute(builder: (_) => InformationScreen()),
                      ),
                      icon: Icon(
                        size: 28,
                        Icons.info,
                        color: Color(0xff371F41),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await context.nav.push(
                          MaterialPageRoute(builder: (_) => SettingsScreen()),
                        );
                        if (!context.mounted) return;
                        context.read<HomeBloc>().add(FetchCategories());
                      },
                      icon: Icon(
                        size: 28,
                        Icons.settings,
                        color: Color(0xff371F41),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                PlayButton(
                  onTap: () async {
                    final selectedTime = await _showTimeSelectionSheet();
                    if (selectedTime == null) return;
                    _startGame(selectedTime);
                  },
                ),
                const SizedBox(height: 30),
                CategoriesInfo(),
                const SizedBox(height: 10),
                //
                BlocBuilder<HomeBloc, HomeState>(
                  builder: (_, state) {
                    if (state is CategoryInitial || state is CategoryLoading) {
                      return const SizedBox(
                        height: 180,
                        child: CommonLoading(),
                      );
                    }
                    if (state is CategoryError) {
                      return CommonError(failure: state.failure);
                    }
                    if (state is CategoryLoaded &&
                        state.categories.isNotEmpty) {
                      return CategoryGridView(categories: state.categories);
                    }
                    return CommonNoData();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<int?> _showTimeSelectionSheet() async {
    return await showModalBottomSheet<int>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      builder: (_) {
        return CommonBottomSheet(
          title: context.l10n.selectGameTime,
          // bottom: AdBannerWidget(),
          children: AppBehaviorConfig.gameTimes.map((seconds) {
            return SizedBox(
              width: double.infinity,
              child: CommonButton(
                text: '${seconds}s',
                onPressed: () => Navigator.pop(context, seconds),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _startGame(int selectedTime) async {
    final homeBloc = context.read<HomeBloc>();
    if (homeBloc.state is! CategoryLoaded) return;

    final state = homeBloc.state as CategoryLoaded;
    final selectedCategories = state.categories.where((e) => e.isSelected);

    final sharedPreferences = getIt<SettingsRepository>();

    context.nav.push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => GameBloc(
            selectedTime,
            sharedPreferences.userUuid,
            selectedCategories.map((category) => category.id).toList(),
            getIt<AssociationsRepository>(),
          ),
          child: GameControlScreen(
            useTilt: sharedPreferences.useTilt,
            child: GameActiveScreen(),
          ),
        ),
      ),
    );
  }
}
