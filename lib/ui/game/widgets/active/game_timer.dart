import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/core/extensions/extensions.dart';

class GameTimer extends StatefulWidget {
  const GameTimer({
    super.key,
    required this.onTimerEnd,
  });
  final void Function() onTimerEnd;

  @override
  State<GameTimer> createState() => _GameTimerState();
}

class _GameTimerState extends State<GameTimer> {
  late Timer _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = context.read<GameBloc>().seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), _timerCallback);
  }

  void _timerCallback(Timer timer) {
    if (_remainingSeconds > 0) {
      return setState(() => _remainingSeconds--);
    }
    widget.onTimerEnd();
    _timer.cancel();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.secondary,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 6,
            spreadRadius: 2,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Text(
        '${_remainingSeconds}s',
        style: context.textTheme.headlineSmall!.copyWith(
          color: context.colors.onSecondary,
        ),
      ),
    );
  }
}
