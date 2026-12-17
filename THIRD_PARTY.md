# Third-Party Notices & Attributions

StudyHelper is licensed under the GNU General Public License v3.0 (`LICENSE`).
It builds upon or integrates the following open-source projects, each verified compatible with GPL-3.0:

1. **Shizuku & Shizuku-API (`dev.rikka.shizuku:api`, `dev.rikka.shizuku:provider`)**
   - Author: RikkaApps (https://github.com/RikkaApps/Shizuku, https://github.com/RikkaApps/Shizuku-API)
   - License: Apache License 2.0
   - Usage: Architectural reference for `app_process` shell-server startup and `ContentProvider.call()` Binder delivery; optional external-Shizuku fallback backend via `Shizuku-API`.

2. **libadb-android (`com.github.MuntashirAkon:libadb-android`)**
   - Author: Muntashir Al-Islam (https://github.com/MuntashirAkon/libadb-android)
   - License: Dual-licensed under GPL-3.0-or-later or Apache License 2.0 (used under GPL-3.0-or-later)
   - Usage: Loopback-only Android Wireless Debugging pairing (SPAKE2) and local ADB connection in `studyhelper-link` (`companion/`).

3. **AndroidHiddenApiBypass (`org.lsposed.hiddenapibypass:hiddenapibypass`)**
   - Author: LSPosed (https://github.com/LSPosed/AndroidHiddenApiBypass)
   - License: Apache License 2.0
   - Usage: Hidden-API access where required inside the privileged `shell-server`.

4. **Flutter & Dart ecosystem packages** (`flutter_riverpod`, `go_router`, `fl_chart`, `flutter_svg`, `pigeon`, `androidx.work:work-runtime-ktx`)
   - Respective BSD-3-Clause / MIT / Apache-2.0 licenses.
