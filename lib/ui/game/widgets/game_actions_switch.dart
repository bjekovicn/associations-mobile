import 'package:flutter/material.dart';

import '/ui/game/widgets/custom_switch.dart';

class GameActionsSwitch extends StatelessWidget {
  const GameActionsSwitch({
    super.key,
    required this.onChanged,
    required this.value,
  });
  final void Function(bool) onChanged;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Dodir',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          CustomSwitch(
            value: value,
            onChanged: onChanged,
          ),
          const SizedBox(width: 8),
          Text(
            'Pokret',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
