package dev.studyhelper.studyhelper.shell;

/**
 * Strictly whitelisted AIDL interface for StudyHelper's built-in shell-server
 * (running as shell UID 2000 or root UID 0 via app_process).
 * No arbitrary shell command execution is exposed.
 */
interface IStudyHelperShellService {
    int getUid();
    boolean ping(String token);
    boolean grantWriteSecureSettings(String packageName);
    boolean setAccessibilityEnabled(String componentFlatName, boolean enabled);
    int getGlobalInt(String key, int defaultValue);
    boolean setAdbLockdownState(int adbEnabled, int adbWifiEnabled, int devSettingsEnabled);
    boolean setAppOpMode(String packageName, String opName, int mode);
    boolean forceStopPackage(String packageName);
    void shutdownServer();
}
