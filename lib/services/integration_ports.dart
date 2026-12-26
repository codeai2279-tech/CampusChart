import '../models/campus_models.dart';

abstract interface class CampusDataProvider {
  Future<List<StudyTask>> loadTasks();

  Future<void> saveTask(StudyTask task);
}

abstract interface class StudyGroupProvider {
  Future<void> joinGroup(String groupId);

  Future<void> startCall(String groupId);
}

abstract interface class LicensedMusicProvider {
  Future<void> openTrack(String trackId);
}

abstract interface class StudentBillingProvider {
  Future<String> loadSubscriptionStatus();

  Future<void> beginCheckout(String planId);
}

// Production adapters should be backed by authenticated server APIs. In
// particular, subscription entitlements must be verified server-side.
