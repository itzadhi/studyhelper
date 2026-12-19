# Keep RoomDatabase subclasses used internally by WorkManager (e.g. WorkDatabase_Impl)
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep class androidx.work.impl.WorkDatabase_Impl {
    *;
}
-keep class dev.studyhelper.studyhelper.data.** { *; }
-keep class dev.studyhelper.studyhelper.protection.EngineHealthWorker {
    public <init>(...);
}
