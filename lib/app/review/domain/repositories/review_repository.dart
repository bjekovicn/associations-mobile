abstract class ReviewRepository {
  /// True once the player was sent to the store listing: never ask again.
  bool get gameReviewed;

  /// Asks the user to review the app: native in-app prompt first, store
  /// listing as a fallback. Remembers that the prompt has been attempted.
  Future<void> requestStoreReview();

  /// Shows the platform's in-app rating sheet, so the rating goes to the
  /// store exactly as the user gives it. Opens the store listing only when
  /// the sheet is not available.
  Future<void> requestInAppRating();
}
