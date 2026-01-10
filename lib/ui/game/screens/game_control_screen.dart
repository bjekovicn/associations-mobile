import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '/core/config/dependencies_config.dart';
import 'game_over_screen.dart';
import '/core/helpers/debouncer.dart';
import '/core/config/app_config.dart';
import '/core/config/game_config.dart';
import '/ui/game/state/game_bloc.dart';
import '/core/audio/audio_module.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/core/extensions/extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/ui/game/widgets/game_actions_switch.dart';
import '../widgets/split_game_screen_overlay.dart';
import '/core/storage/shared_preferences_module.dart';
import '/ui/game/widgets/full_game_screen_overlay.dart';

class GameControlScreen extends StatefulWidget {
  final Widget child;
  final bool useTilt;

  const GameControlScreen({
    super.key,
    required this.child,
    required this.useTilt,
  });

  @override
  State<GameControlScreen> createState() => _GestureScreenState();
}

class _GestureScreenState extends State<GameControlScreen> {
  late bool _isTiltUsed;
  late final GameBloc gameBloc;
  late Debouncer _tiltDebouncer;
  //
  StreamSubscription<AccelerometerEvent>? _tiltSubscription;

  @override
  void initState() {
    super.initState();

    _isTiltUsed = widget.useTilt;
    _tiltDebouncer = Debouncer(
      delay: Duration(milliseconds: GameConfig.tiltDebouncedMs),
    );

    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
    WakelockPlus.enable();

    gameBloc = context.read<GameBloc>();
    if (_isTiltUsed) {
      _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
    }

    final prefsService = getIt<SharedPreferencesService>();
    prefsService.setGamesPlayed(prefsService.gamesPlayed + 1);

    if (prefsService.gamesPlayed % GameConfig.gamesBeforeAd != 0) {
      return gameBloc.add(FetchAssociationsEvent());
    }

    InterstitialAd.load(
      adUnitId: getIt<AppConfig>().interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdFailedToLoad: (_) => gameBloc.add(FetchAssociationsEvent()),
        onAdLoaded: (InterstitialAd ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              gameBloc.add(FetchAssociationsEvent());
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              gameBloc.add(FetchAssociationsEvent());
            },
          );

          ad.show();
        },
      ),
    );
  }

  @override
  void dispose() {
    _tiltSubscription?.cancel();
    WakelockPlus.disable();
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
    return BlocListener<GameBloc, GameState>(
      listener: _handleChanges,
      child: SafeArea(
        child: Scaffold(
          body: Stack(
            children: [
              if (_isTiltUsed)
                FullGameScreenOverlay()
              else
                SplitGameScreenOverlay(),
              //
              GestureDetector(
                onTapDown: _handleTap,
                child: Center(
                  child: widget.child,
                ),
              ),
              GameActionsSwitch(
                onChanged: _handleSwitch,
                value: _isTiltUsed,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleChanges(_, GameState state) async {
    switch (state) {
      case NewAssociationGameState():
        if (getIt<SharedPreferencesService>().useSound) {
          await getIt<SoundPlayerService>().playSwipe();
        }

      case WrongAnswerGameState():
        if (getIt<SharedPreferencesService>().useSound) {
          await getIt<SoundPlayerService>().playIncorrect();
        }

      case CorrectAnswerGameState():
        if (getIt<SharedPreferencesService>().useSound) {
          await getIt<SoundPlayerService>().playCorrect();
        }

      case GameOverState():
        _tiltSubscription?.cancel();
        context.nav.pushReplacement(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: gameBloc,
              child: GameOverScreen(),
            ),
          ),
        );
    }
  }

  void _handleSwitch(bool value) {
    setState(() {
      _isTiltUsed = value;
      getIt<SharedPreferencesService>().setTilt(value);
      if (!_isTiltUsed) {
        _tiltSubscription?.cancel();
      }

      if (_isTiltUsed) {
        _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
      }
    });
  }

  void _handleTap(TapDownDetails details) {
    if (_isTiltUsed || gameBloc.state is! NewAssociationGameState) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final tapPosition = details.globalPosition.dx;

    if (tapPosition < screenWidth / 2) {
      gameBloc.add(AnswerCorrectEvent());
      _showNewAssociation(delayMs: GameConfig.tapDelayMs);
    } else {
      gameBloc.add(AnswerWrongEvent());
      _showNewAssociation(delayMs: GameConfig.tapDelayMs);
    }
  }

  void _handleTilt(AccelerometerEvent event) {
    if (!_isTiltUsed) return;

    if (gameBloc.state is InitialGameState || gameBloc.state is GameOverState) {
      return;
    }

    final ax = event.x;
    final ay = event.y;
    final az = event.z;
    final pitch = atan2(az, sqrt(ax * ax + ay * ay)) * (180 / pi);

    final inNeutralZone = pitch.abs() < GameConfig.tiltThresholdNext;
    final hasAnswered = gameBloc.state is CorrectAnswerGameState ||
        gameBloc.state is WrongAnswerGameState;

    if (!hasAnswered && inNeutralZone) return;

    if (hasAnswered && inNeutralZone) {
      return _tiltDebouncer(
          () => _showNewAssociation(delayMs: GameConfig.tiltDelayMs));
    }

    //INCORRECT ANSWER
    if (pitch > GameConfig.tiltThresholdAnswer) {
      gameBloc.add(AnswerWrongEvent());
    }
    //CORRECT ANSWER
    if (pitch < -GameConfig.tiltThresholdAnswer) {
      gameBloc.add(AnswerCorrectEvent());
    }
  }

  void _showNewAssociation({required int delayMs}) {
    Future.delayed(Duration(milliseconds: delayMs)).then(
      (_) {
        if (gameBloc.state is! GameOverState &&
            gameBloc.state is! InitialGameState) {
          gameBloc.add(ShowAssociationEvent());
        }
      },
    );
  }
}
