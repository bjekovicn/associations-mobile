import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/feedback/data/services/firebase_report_service.dart';
import '/app/feedback/domain/repositories/feedback_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: FeedbackRepository)
class FeedbackRepositoryImpl implements FeedbackRepository {
  final FirebaseReportService _firebaseService;

  FeedbackRepositoryImpl(this._firebaseService);

  @override
  Future<Either<Failure, void>> reportAssociation({
    required String association,
    required String category,
    required String report,
  }) async {
    try {
      await _firebaseService.reportAssociation(
        association: association,
        category: category,
        report: report,
      );

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }

  @override
  Future<Either<Failure, void>> sendGeneralFeedback({
    required String comment,
  }) async {
    try {
      await _firebaseService.sendGeneralFeedback(comment: comment);

      return const Right(null);
    } catch (exception) {
      return Left(FailureMapper.fromException(exception));
    }
  }
}
