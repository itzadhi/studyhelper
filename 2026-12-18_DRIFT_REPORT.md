# Drift Report (2026-12-18)

## DESIGN.md

- **Dark Theme Palette & Glassmorphism:** `DESIGN.md` specifies warm charcoal/espresso-black (`#14100F`, `#1E1917`, `#2A2321`, `#F2EAE4`, `#B79BE0`), whereas `lib/core/theme/app_theme.dart` (`AppColors.dark`) implements OLED `#000000` black glassmorphism (`bgSurface: #A614141A`, `bgSurfaceAlt: #22FFFFFF`, `borderSubtle: #2EFFFFFF`, `accentLavender: #957BFF`, `accentSky: #3DD6F5`, `accentBlush: #FF7A59`) with `GlassContainer` (`lib/shared/widgets/glass_container.dart`, `BackdropFilter`).
- **`PillNav` Tab Count:** `DESIGN.md` describes `PillNav` as a 3-tab capsule (`Home`, `Stats`, `Settings`), whereas `lib/shared/widgets/pill_nav.dart` renders 4 tabs (`Home`, `Stats`, `Groups`, `Settings`).
- **`DoodleBackground` Metrics:** `DESIGN.md` lists `BlockCard` doodle size `118dp` (`left: -14dp`, `bottom: -14dp`, opacity `0.42`/`0.40`) and `StreakCard` size `102dp` (`left: -10dp`, `bottom: -16dp`), whereas `lib/shared/widgets/block_card.dart` uses `94` (`left: -10`, `bottom: -12`, opacity `0.38`/`0.36`) and `88` (`left: -8`, `bottom: -14`, opacity `0.38`/`0.36`).
- **Missing Component Entry:** `lib/shared/widgets/glass_container.dart` (`GlassContainer`) is used across cards and charts in dark mode but is not listed in `DESIGN.md`.

## STRICTNESS.md

- **Removed Feature Still Listed:** `STRICTNESS.md` lists `Invisible Window (FLAG_SECURE / Exclude from Recents)` under *Non-Restriction Preferences (Always Editable)*, whereas `InvisibleWindow` was removed from `pigeons/studyhelper_api.dart`, `MainActivity.kt`, `StudyHelperHostApiImpl.kt`, and `lib/features/settings/presentation/settings_tab.dart`.

## VPN_BLOCKER.md

- **Loosening Policy Wording:** `VPN_BLOCKER.md` states *"loosening rules is gated behind the 10-minute Invincible Window"*, whereas the current engine enforces a one-way tightening policy (`StrictnessPolicy.kt`) where direct loosening is rejected even inside the window (only same-session undo or 30-day delayed removal is permitted).
