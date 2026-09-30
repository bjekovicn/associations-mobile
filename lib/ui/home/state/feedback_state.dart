enum FeedbackKind { general, associationReport }

enum FeedbackStatus { idle, success, failure }

class FeedbackState {
  final FeedbackKind? kind;
  final FeedbackStatus status;

  const FeedbackState({this.kind, this.status = FeedbackStatus.idle});
}
