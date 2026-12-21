import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/ui/game/widgets/review/rate_game_dialog.dart';
import '/ui/shared/state/review/review_cubit.dart';
import '/ui/shared/state/review/review_state.dart';

class ReviewWrapper extends StatefulWidget {
  const ReviewWrapper({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ReviewWrapper> createState() => _ReviewWrapperState();
}

class _ReviewWrapperState extends State<ReviewWrapper> {
  bool _reviewTriggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryShowReview());
  }

  void _tryShowReview() {
    if (_reviewTriggered || !mounted) {
      return;
    }
    _reviewTriggered = true;

    context.read<ReviewCubit>().checkReviewPrompt();
  }

  Future<void> _showRatingDialog() async {
    final cubit = context.read<ReviewCubit>();

    final result = await showDialog<RatingResult>(
      context: context,
      builder: (_) => const RateGameDialog(),
    );

    if (result == null) {
      return cubit.dismissDialog();
    }

    await cubit.submitRating(result);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReviewCubit, ReviewState>(
      listenWhen: (_, current) => current is ReviewDialogRequested,
      listener: (_, __) => _showRatingDialog(),
      child: widget.child,
    );
  }
}
