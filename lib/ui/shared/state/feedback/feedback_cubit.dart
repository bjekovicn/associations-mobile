import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/feedback/domain/repositories/feedback_repository.dart';
import '/ui/shared/state/feedback/feedback_state.dart';

@injectable
class FeedbackCubit extends Cubit<FeedbackState> {
  final FeedbackRepository _repository;

  FeedbackCubit(this._repository) : super(const FeedbackState());

  Future<void> sendGeneralFeedback(String comment) async {
    if (state.isSending) {
      return;
    }
    emit(const FeedbackState(
      kind: FeedbackKind.general,
      status: FeedbackStatus.sending,
    ));

    final result = await _repository.sendGeneralFeedback(comment: comment);

    emit(FeedbackState(
      kind: FeedbackKind.general,
      status:
          result.isRight() ? FeedbackStatus.success : FeedbackStatus.failure,
    ));
  }

  Future<void> reportAssociation({
    required String association,
    required String category,
    required String report,
  }) async {
    if (state.isSending) {
      return;
    }
    emit(const FeedbackState(
      kind: FeedbackKind.associationReport,
      status: FeedbackStatus.sending,
    ));

    final result = await _repository.reportAssociation(
      association: association,
      category: category,
      report: report,
    );

    emit(FeedbackState(
      kind: FeedbackKind.associationReport,
      status:
          result.isRight() ? FeedbackStatus.success : FeedbackStatus.failure,
    ));
  }
}
