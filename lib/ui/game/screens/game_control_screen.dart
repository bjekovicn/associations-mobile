import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '/di.dart';
import '/core/helpers/debouncer.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/ui/game/widgets/game_actions_switch.dart';
import '/ui/game/widgets/split_screen_overlay.dart';
import '/core/storage/shared_preferences_module.dart';

const _tiltThreshold = 30;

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
  var _isGameOver = false;
  StreamSubscription<AccelerometerEvent>? _tiltSubscription;
  late Debouncer _tiltDebouncer;

  @override
  void initState() {
    _isTiltUsed = widget.useTilt;
    gameBloc = context.read<GameBloc>();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);
    if (_isTiltUsed) {
      _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
    }
    _tiltDebouncer = Debouncer(
      delay: Duration(milliseconds: 450),
    );
    super.initState();
  }

  @override
  void dispose() {
    _tiltSubscription?.cancel();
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
      listener: (_, state) {
        if (state is! GameOverState) return;
        //ON GAME END CANCEL LISTENING AND DO NOT SHOW SPLIT SCREEN OVERLAY
        setState(() {
          _isGameOver = true;
          _tiltSubscription?.cancel();
        });
      },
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
            BlocBuilder<GameBloc, GameState>(
              builder: (_, state) {
                if (state is GameOverState) return SizedBox();
                return GameActionsSwitch(
                  onChanged: _handleSwitch,
                  value: _isTiltUsed,
                );
              },
            ),
          ],
        ),
      ),
    );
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
    if (_isGameOver || _isTiltUsed) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final tapPosition = details.globalPosition.dx;
    final gameBloc = context.read<GameBloc>();

    if (tapPosition < screenWidth / 2) {
      gameBloc.add(AnswerCorrectEvent());
      _showNewAssociation(delayMs: 600);
    } else {
      gameBloc.add(AnswerWrongEvent());
      _showNewAssociation(delayMs: 600);
    }
  }

  void _handleTilt(AccelerometerEvent event) {
    if (_isGameOver || !_isTiltUsed) return;

    final ax = event.x;
    final ay = event.y;
    final az = event.z;
    final pitch = atan2(az, sqrt(ax * ax + ay * ay)) * (180 / pi);

    final inNeutralZone = pitch.abs() < _tiltThreshold;
    final hasAnswered = gameBloc.state is CorrectAnswerGameState ||
        gameBloc.state is WrongAnswerGameState;

    if (!hasAnswered && inNeutralZone) return;

    if (hasAnswered && inNeutralZone) {
      return _tiltDebouncer(() => _showNewAssociation(delayMs: 450));
    }

    if (pitch > _tiltThreshold) {
      if (gameBloc.state is GameOverState) return;
      gameBloc.add(AnswerWrongEvent());
    } else if (pitch < -_tiltThreshold) {
      if (gameBloc.state is GameOverState) return;
      gameBloc.add(AnswerCorrectEvent());
    }
  }

  void _showNewAssociation({required int delayMs}) {
    Future.delayed(Duration(milliseconds: delayMs)).then(
      (_) {
        if (gameBloc.state is GameOverState) return;
        gameBloc.add(ShowAssociationEvent());
      },
    );
  }
}
