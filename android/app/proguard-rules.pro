# AGP 9 R8 strict full mode keeps Room database classes but can drop
# the no-arg constructor Room uses via reflection. WorkManager then
# crashes at process start:
#   Unable to get provider androidx.startup.InitializationProvider
#   Failed to create an instance of class androidx.work.impl.WorkDatabase
# Room 2.7 ships this keep rule; flutter_downloader still pulls older Room.
-keep class * extends androidx.room.RoomDatabase { void <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
