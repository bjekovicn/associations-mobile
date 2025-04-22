import 'dart:math';
import 'dart:async';

import 'package:associations/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/ui/game/widgets/game_actions_switch.dart';
import '/ui/game/widgets/split_screen_overlay.dart';
import '/core/storage/shared_preferences_module.dart';

const _tiltThreshold = 30.0;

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
  late bool _useTilt;
  late final GameBloc gameBloc;
  StreamSubscription<AccelerometerEvent>? _tiltSubscription;

  @override
  void initState() {
    _useTilt = widget.useTilt;
    gameBloc = context.read<GameBloc>();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);
    if (_useTilt) {
      _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
    }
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
          _useTilt = true;
          _tiltSubscription?.cancel();
        });
      },
      child: Scaffold(
        body: Stack(
          children: [
            if (!_useTilt) SplitScreenOverlay(),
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
                  value: _useTilt,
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
      _useTilt = value;
      getIt<SharedPreferencesService>().setTilt(value);
      if (!_useTilt) {
        _tiltSubscription?.cancel();
      }

      if (_useTilt) {
        _tiltSubscription = accelerometerEventStream().listen(_handleTilt);
      }
    });
  }

  void _handleTap(TapDownDetails details) {
    if (_useTilt) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final tapPosition = details.globalPosition.dx;
    final gameBloc = context.read<GameBloc>();

    if (tapPosition < screenWidth / 2) {
      gameBloc.add(AnswerCorrectEvent());
    } else {
      gameBloc.add(AnswerWrongEvent());
    }
  }

  void _handleTilt(AccelerometerEvent event) {
    final ax = event.x;
    final ay = event.y;
    final az = event.z;

    final pitch = atan2(az, sqrt(ax * ax + ay * ay)) * (180 / pi);

    if (pitch > _tiltThreshold) {
      gameBloc.add(AnswerWrongEvent());
    } else if (pitch < -_tiltThreshold) {
      gameBloc.add(AnswerCorrectEvent());
    }
  }
}
