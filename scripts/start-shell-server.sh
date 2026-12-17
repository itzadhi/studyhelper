#!/usr/bin/env sh
# Starts StudyHelper's built-in privileged shell-server (UID 2000) via ADB.
# Usage:
#   sh scripts/start-shell-server.sh <SESSION_TOKEN>
# Or copy the exact one-line command from Settings -> 30-Day Protection -> Enhanced Protection.

set -eu

TOKEN="${1:-}"
if [ -z "$TOKEN" ]; then
  echo "Usage: $0 <SESSION_TOKEN>"
  echo "Copy your session token or one-line command from StudyHelper -> 30-Day Protection."
  exit 1
fi

PKG="dev.studyhelper.studyhelper"
APK_PATH="$(adb shell pm path "$PKG" | head -n 1 | tr -d '\r' | sed 's/^package://')"
if [ -z "$APK_PATH" ]; then
  echo "Error: $PKG is not installed on the connected device."
  exit 1
fi

echo "Starting StudyHelper shell-server from $APK_PATH ..."
adb shell "CLASSPATH=$APK_PATH nohup app_process /system/bin --nice-name=studyhelper_shell dev.studyhelper.studyhelper.shell.ShellServerMain --package=$PKG --token=$TOKEN >/dev/null 2>&1 &"
echo "Done. Check StudyHelper -> 30-Day Protection -> Enhanced Protection."
