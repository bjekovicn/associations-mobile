# App-specific R8 rules. Flutter, ObjectBox, Firebase and Google Mobile Ads
# ship their own consumer rules, so this file only needs project extras.
# AGP 9 fails the build when a listed proguard file is missing.

# Flutter references Play Core (deferred components) that this app does not use.
-dontwarn com.google.android.play.core.**
