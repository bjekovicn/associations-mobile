import 'dart:math';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '/ui/game/screens/game_over_screen.dart';
import '/core/helpers/debouncer.dart';
import '/core/config/app_behavior_config.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/state/game/game_event.dart';
import '/ui/game/state/game/game_state.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/overlays/split_game_screen_overlay.dart';
import '/ui/game/widgets/overlays/full_game_screen_overlay.dart';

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
      delay: Duration(milliseconds: AppBehaviorConfig.tiltDebouncedMs),
    );

    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
    WakelockPlus.enable();

    gameBloc = context.read<GameBloc>();
    if (_isTiltUsed) {
      _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
    }

    gameBloc.add(StartGameEvent());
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
            ],
          ),
        ),
      ),
    );
  }

  void _handleChanges(BuildContext _, GameState state) {
    if (state is! GameOverState) {
      return;
    }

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

  void _handleTap(TapDownDetails details) {
    if (_isTiltUsed || gameBloc.state is! NewAssociationGameState) {
      return;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final tapPosition = details.globalPosition.dx;

    if (tapPosition < screenWidth / 2) {
      gameBloc.add(AnswerCorrectEvent());
      _showNewAssociation(delayMs: AppBehaviorConfig.tapDelayMs);
    } else {
      gameBloc.add(AnswerWrongEvent());
      _showNewAssociation(delayMs: AppBehaviorConfig.tapDelayMs);
    }
  }

  void _handleTilt(AccelerometerEvent event) {
    if (!_isTiltUsed) {
      return;
    }

    if (gameBloc.state is InitialGameState || gameBloc.state is GameOverState) {
      return;
    }

    final ax = event.x;
    final ay = event.y;
    final az = event.z;
    final pitch = atan2(az, sqrt(ax * ax + ay * ay)) * (180 / pi);

    final inNeutralZone = pitch.abs() < AppBehaviorConfig.tiltThresholdNext;
    final hasAnswered = gameBloc.state is CorrectAnswerGameState ||
        gameBloc.state is WrongAnswerGameState;

    if (!hasAnswered && inNeutralZone) {
      return;
    }

    if (hasAnswered && inNeutralZone) {
      return _tiltDebouncer(
          () => _showNewAssociation(delayMs: AppBehaviorConfig.tiltDelayMs));
    }

    //INCORRECT ANSWER
    if (pitch > AppBehaviorConfig.tiltThresholdAnswer) {
      gameBloc.add(AnswerWrongEvent());
    }
    //CORRECT ANSWER
    if (pitch < -AppBehaviorConfig.tiltThresholdAnswer) {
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
