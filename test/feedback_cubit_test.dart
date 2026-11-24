import 'dart:async';

import 'package:associations/app/feedback/domain/repositories/feedback_repository.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:associations/ui/shared/state/feedback/feedback_cubit.dart';
import 'package:associations/ui/shared/state/feedback/feedback_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  final Completer<void> gate = Completer<void>();
  int generalCalls = 0;
  int reportCalls = 0;

  @override
  Future<Either<Failure, void>> sendGeneralFeedback({
    required String comment,
  }) async {
    generalCalls++;
    await gate.future;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> reportAssociation({
    required String association,
    required String category,
    required String report,
  }) async {
    reportCalls++;
    await gate.future;
    return const Right(null);
  }
}

void main() {
  late _FakeFeedbackRepository repository;
  late FeedbackCubit cubit;

  setUp(() {
    repository = _FakeFeedbackRepository();
    cubit = FeedbackCubit(repository);
  });

  tearDown(() => cubit.close());

  test('repeated sendGeneralFeedback while sending is sent only once', () async {
    final first = cubit.sendGeneralFeedback('hello');
    final second = cubit.sendGeneralFeedback('hello');
    final third = cubit.sendGeneralFeedback('hello');

    expect(cubit.state.status, FeedbackStatus.sending);

    repository.gate.complete();
    await Future.wait([first, second, third]);

    expect(repository.generalCalls, 1);
    expect(cubit.state.status, FeedbackStatus.success);
  });

  test('a report is ignored while another submission is in flight', () async {
    final general = cubit.sendGeneralFeedback('hello');
    final report = cubit.reportAssociation(
      association: 'a',
      category: 'c',
      report: 'r',
    );

    repository.gate.complete();
    await Future.wait([general, report]);

    expect(repository.generalCalls, 1);
    expect(repository.reportCalls, 0);
  });

  test('can send again after the previous submission finished', () async {
    repository.gate.complete();

    await cubit.sendGeneralFeedback('one');
    await cubit.sendGeneralFeedback('two');

    expect(repository.generalCalls, 2);
  });
}
