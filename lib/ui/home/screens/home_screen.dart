import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_behavior_config.dart';
import '/core/extensions/extensions.dart';
import '/core/gen/assets.gen.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/state/home/home_event.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/category/categories_info.dart';
import '/ui/home/widgets/category/category_grid_view.dart';
import '/ui/home/widgets/game_setup/play_button.dart';
import '/ui/home/widgets/other_game/other_game_section.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/common/common_button.dart';
import '/ui/common/overlays/common_bottom_sheet.dart';
import '/ui/common/status/common_error.dart';
import '/ui/common/status/common_loading.dart';
import '/ui/common/status/common_no_data.dart';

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
        backgroundColor: context.colors.background,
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
                      onPressed: () => context.nav.go(const InformationRoute()),
                      icon: Icon(
                        size: 28,
                        Icons.info,
                        color: context.colors.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await context.nav.go(const SettingsRoute());
                        if (!context.mounted) {
                          return;
                        }
                        context.read<HomeBloc>().add(FetchCategories());
                      },
                      icon: Icon(
                        size: 28,
                        Icons.settings,
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                PlayButton(
                  onTap: () async {
                    final selectedTime = await _showTimeSelectionSheet();
                    if (selectedTime == null) {
                      return;
                    }
                    _startGame(selectedTime);
                  },
                ),
                const OtherGameSection(),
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
    if (homeBloc.state is! CategoryLoaded) {
      return;
    }

    final state = homeBloc.state as CategoryLoaded;

    final useTilt = context.read<SettingsCubit>().state.useTilt;

    context.nav.go(
      GameRoute(
        seconds: selectedTime,
        categoryIds: state.selectedIds.toList(),
        useTilt: useTilt,
      ),
    );
  }
}
