/// How an offer of a rewarded ad ended.
enum RewardResult {
  /// Watched to the end: the player gets the reward.
  earned,

  /// Closed too early: no reward.
  closedEarly,

  /// No ad could be shown.
  unavailable,
}
