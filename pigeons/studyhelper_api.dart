import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'studyhelper',
    dartOut: 'lib/core/bridge/studyhelper_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/app/src/main/kotlin/dev/studyhelper/studyhelper/bridge/StudyHelperApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'dev.studyhelper.studyhelper.bridge'),
  ),
)
enum PermissionType {
  usageAccess,
  accessibility,
  overlay,
  notifications,
  batteryOptimization,
  deviceAdmin,
}

class PermissionStatus {
  const PermissionStatus({
    required this.usageAccess,
    required this.accessibility,
    required this.overlay,
    required this.notifications,
    required this.batteryOptimization,
    required this.deviceAdmin,
  });

  final bool usageAccess;
  final bool accessibility;
  final bool overlay;
  final bool notifications;
  final bool batteryOptimization;
  final bool deviceAdmin;
}

class AppInfo {
  const AppInfo({
    required this.packageName,
    required this.appName,
    required this.isMonitored,
    this.iconBytes,
  });

  final String packageName;
  final String appName;
  final bool isMonitored;
  final Uint8List? iconBytes;
}

@HostApi()
abstract class StudyHelperHostApi {
  PermissionStatus getPermissionStatus();
  void requestPermission(PermissionType type);
  void openOemBatterySettings();

  @async
  List<AppInfo> getInstalledApps(bool includeIcons);
  List<String> getMonitoredPackages();
  void setAppMonitored(String packageName, bool monitored);
  void setMonitoredPackages(List<String> packages);
}
