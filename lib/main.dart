import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/di.dart';
import '/ui/home/state/home_bloc.dart';
import 'ui/home/screens/home_screen.dart';
import '/core/storage/shared_preferences_module.dart';

final navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  //
  final prefsService = getIt<SharedPreferencesService>();
  await prefsService.init();
  //

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (_) => getIt<HomeBloc>(),
        child: HomeScreen(),
      ),
      builder: (_, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(1),
          ),
          child: child!,
        );
      },
    );
  }
}
