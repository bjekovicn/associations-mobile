# App-specific R8 rules. Flutter, ObjectBox, Firebase and Google Mobile Ads
# ship their own consumer rules, so this file only needs project extras.
# AGP 9 fails the build when a listed proguard file is missing.

# Flutter references Play Core (deferred components) that this app does not use.
-dontwarn com.google.android.play.core.**

# Room creates each database by reflection (`<Name>_Impl` and its empty
# constructor). R8 in AGP 9 removed that constructor for WorkManager's
# WorkDatabase (pulled in by AdMob), and the app crashed at startup with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
