import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '/di.dart';
import 'game_over_screen.dart';
import '/core/helpers/debouncer.dart';
import '/ui/game/state/game_bloc.dart';
import '/core/audio/audio_module.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/core/extensions/extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/ui/game/widgets/game_actions_switch.dart';
import '/ui/game/widgets/split_screen_overlay.dart';
import '/core/storage/shared_preferences_module.dart';

const _tiltThresholdNext = 37;
const _tiltThresholdAnswer = 42;
const _tapDelayMs = 1100;
const _tiltDelayMs = 800;
const _tiltDebouncedMs = 800;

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
  StreamSubscription<AccelerometerEvent>? _tiltSubscription;
  late Debouncer _tiltDebouncer;

  @override
  void initState() {
    _isTiltUsed = widget.useTilt;
    _tiltDebouncer = Debouncer(delay: Duration(milliseconds: _tiltDebouncedMs));

    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
    WakelockPlus.enable();

    gameBloc = context.read<GameBloc>();
    if (_isTiltUsed) {
      _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
    }

    Future.delayed(Duration(seconds: 2), () {
      gameBloc.add(FetchAssociationsEvent());
    });

    super.initState();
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
              if (!_isTiltUsed) SplitScreenOverlay(),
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
      _showNewAssociation(delayMs: _tapDelayMs);
    } else {
      gameBloc.add(AnswerWrongEvent());
      _showNewAssociation(delayMs: _tapDelayMs);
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

    final inNeutralZone = pitch.abs() < _tiltThresholdNext;
    final hasAnswered = gameBloc.state is CorrectAnswerGameState ||
        gameBloc.state is WrongAnswerGameState;

    if (!hasAnswered && inNeutralZone) return;

    if (hasAnswered && inNeutralZone) {
      return _tiltDebouncer(() => _showNewAssociation(delayMs: _tiltDelayMs));
    }

    //INCORRECT ANSWER
    if (pitch > _tiltThresholdAnswer) {
      gameBloc.add(AnswerWrongEvent());
    }
    //CORRECT ANSWER
    if (pitch < -_tiltThresholdAnswer) {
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
