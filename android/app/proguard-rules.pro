# Picked up automatically by the Flutter Gradle plugin for release builds.

# WorkManager (PacingAlertWorker) keeps its jobs in a Room database, which
# Room 2.6.x creates by reflection through the no-argument constructor of
# the generated *_Impl class. Room 2.6's own rule keeps the class but not the
# constructor, and R8 full mode then removes it: release builds crashed at
# launch with "NoSuchMethodException: WorkDatabase_Impl.<init>".
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
