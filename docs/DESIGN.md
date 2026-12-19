# StudyHelper Design System (`DESIGN.md`)

## Brand & Aesthetic Direction
- **Niche:** Zero-Cloud, Study-Gated Focus & Mindful Friction Companion for students and deep-work sessions.
- **Visual System:** Tactile, crisp **Sketchbook Paper & Ink** — flat solid surfaces with `1.5dp` ink borders, `24dp` rounded cards (`AppRadii.card`), `28dp` hero header radius (`AppRadii.hero`), floating capsule bottom nav (`PillNav`), and zero background photos, glassmorphism, or blur.
- **Light Theme ("Warm Sketchbook Paper"):**
  - Canvas `#FAF7F0`, Surface `#FFFFFF`, Surface Alt `#F2ECE1`
  - Ink `#1C1B18`, Secondary `#57534E`
  - Subtle border `#DFD8C8`, Strong border `#292524`
  - Card tints: Butter `#FFF1B8`, Sage `#D4F0DE`, Sky `#D2ECFA`, Peach `#FFE0D4`, Periwinkle `#E0E3FC`
  - Accents: Cobalt `#2B4CE0`, Teal `#0F766E`, Coral `#C2412D`, Amber `#9A5B04`, Mint `#15803D`, `onAccent` `#FFFFFF`
  - Circle button: `#1C1B18` bg / `#FAF7F0` fg
- **Dark Theme ("Midnight Sketchpad"):**
  - Canvas `#14161A`, Surface `#1D2026`, Surface Alt `#262A33`
  - Ink `#F5F2EB`, Secondary `#B3B0A6`
  - Subtle border `#333844`, Strong border `#525A6D`
  - Card tints: Butter `#2B2516`, Sage `#172921`, Sky `#172536`, Peach `#2E1E1B`, Periwinkle `#212036`
  - Accents: Cobalt `#8AA6FF`, Teal `#5EEAD4`, Coral `#FCA58E`, Amber `#FDE047`, Mint `#86EFAC`, `onAccent` `#111318`
  - Circle button: `#F5F2EB` bg / `#14161A` fg
- **Theme Persistence:** System / Light / Dark persisted via Android `SharedPreferences` and applied in `MainActivity.onCreate` before the first Flutter frame to prevent cold-start flashes.

## Mascot & Doodle System ("Pip")
- **Companion:** **Pip**, an original hand-drawn Desk-Lamp & Ink-Spark doodle companion (`assets/illustrations/pip_*.svg`, zero dragon assets).
- **Poses (`PipPose`):** `waving`, `reading`, `timer`, `shield`, `resting`, `celebrating` (with `_light` and `_dark` variants).
- **Margin Motifs (`DoodleMotif`):** `notebook`, `hourglass`, `spark`, `mug` (`assets/illustrations/motif_*.svg`), rendered behind card content via `DoodleCard` / `DoodleMotifBackground`.
- **Native Overlay Art:** `PipLampDoodleView.kt` renders Pip directly on Android `Canvas` in the native `BlockActivity` with zero external image dependencies.

## Radii & Spacing
- **Spacing grid:** `4, 8, 12, 16, 20, 24, 32` dp
- **Card radius:** `24.0` dp (`AppRadii.card`)
- **Hero header radius:** `28.0` dp (`AppRadii.hero`)
- **Small tile radius:** `16.0` dp (`AppRadii.tile`)
- **Pill / Chip radius:** `999.0` dp (`AppRadii.pill`)

## Reusable Components (`lib/shared/widgets/`)
1. `PipDoodle`: Theme-aware static SVG companion (`PipPose`) wrapped with semantic accessibility labels.
2. `DoodleHeader`: Full-bleed sketchbook header with eyebrow, mixed-weight title, right-anchored `PipDoodle`, optional `GoalBar`, and optional `trailingChip`.
3. `DoodleCard`: Solid `1.5dp`-bordered card (`24dp` radius) with optional `DoodleMotifBackground` margin illustration.
4. `DoodleMotifBackground`: Positioned, theme-aware margin motif (`DoodleMotif`).
5. `CircleArrowButton`: High-contrast circular action button (`#1C1B18` in Light, `#F5F2EB` in Dark).
6. `TimerChip`: Pill countdown/limit chip (`14m 53s` / `5m limit`).
7. `BlockCard` / `StreakCard`: Action cards built on `DoodleCard` with `DoodleMotif` accents and `TimerChip`.
8. `GoalBar`: Pill-shaped interactive prompt bar (`Choose a goal`) with `CircleArrowButton`.
9. `PillNav`: Floating 4-tab solid capsule bottom nav (`Home`, `Stats`, `Groups`, `Settings`).
10. `StatCard`: `2dp` accented Usage/Block selector card with circular clock badge.
11. `ChartCard`: `"Your Time Detoxed"` smooth area chart (`fl_chart`) with ascending right-side axis.
12. `FocusScoreCard`: Semi-circle `0–100` Focus Score arc gauge, 3 solid `DoodleCard` pillar pills (`Overnight`, `Focus`, `Detox`), explainer, and `Screen Time` / `Distracting Apps` comparison bars.
