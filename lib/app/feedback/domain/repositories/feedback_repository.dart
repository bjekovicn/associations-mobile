import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';

abstract class FeedbackRepository {
  Future<Either<Failure, void>> reportAssociation({
    required String association,
    required String category,
    required String report,
  });

  Future<Either<Failure, void>> sendGeneralFeedback({
    required String comment,
  });
}
