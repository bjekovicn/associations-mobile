enum FeedbackKind { general, associationReport }

enum FeedbackStatus { idle, sending, success, failure }

class FeedbackState {
  final FeedbackKind? kind;
  final FeedbackStatus status;

  const FeedbackState({this.kind, this.status = FeedbackStatus.idle});

  bool get isSending => status == FeedbackStatus.sending;
}
