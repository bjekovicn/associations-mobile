import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/reward_result.dart';
import '/app/associations/domain/entities/category_entity.dart';
import '/app/unlocks/domain/logic/unlock_category.dart';
import '/ui/home/state/unlock/unlock_state.dart';

/// The offer to open a locked category with a rewarded ad.
@injectable
class UnlockCubit extends Cubit<UnlockState> {
  final UnlockCategory _unlock;

  /// Grows with every offer, so an ad that loads after the player closed the
  /// offer is not shown.
  int _offer = 0;

  UnlockCubit(this._unlock) : super(const UnlockState(UnlockStatus.idle));

  void open() {
    _offer++;
    emit(const UnlockState(UnlockStatus.idle));
    _unlock.offered();
  }

  void dismiss() => _offer++;

  Future<void> watchAd(CategoryEntity category) async {
    if (state.status == UnlockStatus.loading) {
      return;
    }
    final offer = _offer;
    emit(const UnlockState(UnlockStatus.loading));
    final ready = await _unlock.prepare();
    if (isClosed || offer != _offer) {
      return;
    }
    if (!ready) {
      emit(const UnlockState(UnlockStatus.unavailable));
      return;
    }
    final result = await _unlock.show(category);
    if (isClosed) {
      return;
    }
    emit(
      UnlockState(
        switch (result) {
          RewardResult.earned => UnlockStatus.unlocked,
          RewardResult.closedEarly => UnlockStatus.closedEarly,
          RewardResult.unavailable => UnlockStatus.unavailable,
        },
      ),
    );
  }
}
