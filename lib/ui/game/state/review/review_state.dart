class RatingResult {
  final int rating;
  final String? comment;

  const RatingResult({
    required this.rating,
    this.comment,
  });

  bool get isNegative => rating <= 3;
}

abstract class ReviewState {}

class ReviewIdle extends ReviewState {}

/// The UI should show the custom rating dialog and report the result back
/// through [ReviewCubit.submitRating] (or [ReviewCubit.dismissDialog]).
class ReviewDialogRequested extends ReviewState {}
