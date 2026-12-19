param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("doctor", "screencap", "uidump", "standin", "cleanup")]
    [string]$Action,

    [string]$RunId = "default",
    [string]$StepName = "step",
    [string]$Serial = ""
)

$ErrorActionPreference = "Stop"
$ArtifactDir = Join-Path "verification-artifacts" $RunId
New-Item -ItemType Directory -Force -Path $ArtifactDir | Out-Null

function Resolve-DeviceSerial {
    if ($Serial -ne "") { return $Serial }
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $lines = adb devices 2>&1 | Select-String "\tdevice$"
    $ErrorActionPreference = $prevPref
    if (-not $lines) { return "" }
    return $lines[0].ToString().Split("`t")[0].Trim()
}

switch ($Action) {
    "doctor" {
        $manifest = Get-Content "android\app\src\main\AndroidManifest.xml" -Raw
        $hasInternet = $manifest -match 'android\.permission\.INTERNET'
        Write-Output "offline_manifest_clean=$(-not $hasInternet)"
        if ($hasInternet) {
            Write-Error "Offline AndroidManifest.xml must not declare INTERNET permission."
            exit 1
        }

        $dev = Resolve-DeviceSerial
        if ($dev -eq "") {
            Write-Output "adb_device=none (use -Action standin for headless verification)"
            exit 0
        }
        Write-Output "adb_device=$dev"
        $pkg = adb -s $dev shell pm list packages dev.studyhelper.studyhelper
        Write-Output "package=$pkg"
        $ver = adb -s $dev shell dumpsys package dev.studyhelper.studyhelper | Select-String "versionCode=|versionName="
        Write-Output ($ver | Out-String).Trim()
        $focus = adb -s $dev shell dumpsys window | Select-String "mCurrentFocus"
        Write-Output ($focus | Out-String).Trim()
    }

    "screencap" {
        $dev = Resolve-DeviceSerial
        if ($dev -eq "") { throw "No ADB device attached." }
        $outPng = Join-Path $ArtifactDir "$StepName.png"
        cmd /c "adb -s $dev exec-out screencap -p > `"$outPng`""
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Write-Output "Saved screenshot: $outPng"
    }

    "uidump" {
        $dev = Resolve-DeviceSerial
        if ($dev -eq "") { throw "No ADB device attached." }
        $outXml = Join-Path $ArtifactDir "$StepName.xml"
        adb -s $dev shell uiautomator dump /sdcard/verify_ui.xml | Out-Null
        adb -s $dev pull /sdcard/verify_ui.xml $outXml | Out-Null
        Write-Output "Saved UI dump: $outXml"
    }

    "standin" {
        $logFile = Join-Path $ArtifactDir "standin-log.txt"
        $lines = @()
        $lines += "=== StudyHelper Stand-In Verification ($RunId) ==="
        $lines += "Timestamp: $(Get-Date -Format o)"

        $l10nOut = dart run scripts/check_l10n.dart 2>&1
        if ($LASTEXITCODE -ne 0) { $l10nOut | Out-File $logFile; throw "check_l10n failed" }
        $lines += ($l10nOut | Out-String).Trim()

        $fmtOut = dart format --output=none --set-exit-if-changed lib test 2>&1
        if ($LASTEXITCODE -ne 0) { $fmtOut | Out-File $logFile; throw "dart format failed" }
        $lines += ($fmtOut | Out-String).Trim()

        $anOut = flutter analyze 2>&1
        if ($LASTEXITCODE -ne 0) { $anOut | Out-File $logFile; throw "flutter analyze failed" }
        $lines += ($anOut | Out-String).Trim()

        $testOut = flutter test 2>&1
        if ($LASTEXITCODE -ne 0) { $testOut | Out-File $logFile; throw "flutter test failed" }
        $lines += ($testOut | Out-String).Trim()

        $lines | Out-File -FilePath $logFile -Encoding utf8
        Write-Output "Stand-in verification passed. Proof saved to: $logFile"
    }

    "cleanup" {
        $dev = Resolve-DeviceSerial
        if ($dev -ne "") {
            adb -s $dev shell rm -f /sdcard/verify_ui.xml | Out-Null
            adb -s $dev shell am force-stop dev.studyhelper.studyhelper | Out-Null
            Write-Output "Stopped app and cleaned device scratch on $dev. Artifacts kept in $ArtifactDir"
        } else {
            Write-Output "No ADB device attached; preserved artifacts in $ArtifactDir"
        }
    }
}
