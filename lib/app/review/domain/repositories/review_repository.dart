abstract class ReviewRepository {
  /// Asks the user to review the app: native in-app prompt first, store
  /// listing as a fallback. Remembers that the prompt has been attempted.
  Future<void> requestStoreReview();
}
