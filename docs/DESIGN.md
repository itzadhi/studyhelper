# StudyHelper Design System (`DESIGN.md`)

## Aesthetic Direction
- **Layout & Structure:** Reference-matched rounded cards (`28dp`), `32dp` header bottom radius, flat pastel cards in Light mode, floating capsule bottom nav (`PillNav`), and mixed-weight geometric headings.
- **Dark Theme (Default — Warm Study Photo + Translucent Glass):** Pure OLED black (`#000000`) base with blurred (`sigmaX: 10, sigmaY: 10`) `assets/images/dark_bg.jpg` (`0.55` dark scrim), `#151210` card surfaces (`0.80` glass alpha via `GlassContainer`), `#201B18` surface-high, `#F3F3F7` primary text, `#A4A6B3` secondary text, `#26FFFFFF` subtle border / `#36FFFFFF` strong border, deep tinted cards (`#1F1933` lavender, `#112330` sky, `#2C171E` pink, `#181D36` periwinkle), `#A58EFF` lavender primary accent, `#3DD6F5` cyan, `#FF7A59` ember, `#4BE3A3` mint.
- **Light Theme (Pastel Calm):** `#EFEFF4` canvas, `#FFFFFF` surface, `#1A1220` ink, `#4E495D` secondary text, `#5E3ED9` lavender accent (`#7A5AF8` `navActiveBg`), `#076A96` sky accent, `#B8325A` blush accent, flat pastel cards (`#D5B9F2` lavender, `#9ED1EA` sky, `#FFC1D1` pink, `#BFC6F2` periwinkle).
- **Theme Persistence:** System / Light / Dark persisted via Android `SharedPreferences` and applied in `MainActivity.onCreate` before the first Flutter frame to prevent cold-start flashes.

## Radii & Spacing
- **Spacing grid:** `4, 8, 12, 16, 20, 24, 32` dp
- **Card radius:** `28.0` dp (`AppRadii.card`)
- **Hero header radius:** `32.0` dp (`AppRadii.hero`)
- **Pill / Chip radius:** `999.0` dp (`AppRadii.pill`)
- **Small tile radius:** `16.0` dp (`AppRadii.tile`)

## Reusable Components (`lib/shared/widgets/`)
1. `CircleArrowButton`: High-contrast circular action button (`#1A1220` in Light, `#F2EAE4` in Dark).
2. `TimerChip`: Pill countdown/limit chip (`14m 53s` / `5m limit`).
3. `BlockCard` / `StreakCard`: Tinted pastel/dark-tinted cards with original line-art doodles (`CalmDoodle`, `CloudyDoodle`).
4. `GoalBar`: Pill-shaped interactive prompt bar (`Choose a goal`) with `CircleArrowButton`.
5. `PillNav`: Floating 4-tab solid capsule bottom nav (`Home`, `Stats`, `Groups`, `Settings`) without glassmorphism/blur.
6. `StatCard`: `2dp` pastel-bordered Usage/Block selector card with circular clock badge.
7. `ChartCard`: `"Your Time Detoxed"` smooth area chart (`fl_chart`) with `0m, 15m, 30m, 60m` ascending right-side axis.
8. `GlassContainer`: Translucent (`0.80` alpha) card surface in Dark mode, opaque in Light mode, with `ClipRRect` and `1px` `borderSubtle` rim.
9. `FocusScoreCard`: Semi-circle `0–100` Focus Score arc gauge, 3 frosted-look pillar pills (`Overnight`, `Focus`, `Detox`), explainer, and `Screen Time` / `Distracting Apps` comparison bars.
10. `MascotHeader`: Full-bleed header with right-anchored `MascotSvg` (`132dp` with `GoalBar` or `116dp` without), fading smoothly into the dark backdrop in Dark mode.
11. `DoodleBackground`: Theme-aware SVG line-art (`assets/illustrations/*_{light|dark}.svg`) with optional `right` anchoring and `ColorFilter` tinting:
   - `BlockCard` (`168dp` minHeight): `size: 84dp`, `left: -14dp`, `bottom: -14dp`, opacity `0.34` (light) / `0.30` (dark).
   - `StreakCard` (`136dp` minHeight): `size: 88dp`, `left: -8dp`, `bottom: -14dp`, opacity `0.38` (light) / `0.36` (dark).

## Protection Screen (`/protection`)
- Uses `AppColors` (`cardLavender`, `accentLavender`, `bgSurface`, `borderSubtle`, `textPrimary`, `textSecondary`), `AppRadii.card` (`28dp`), `AppRadii.pill`, and `AppSpacing` tokens for both Light and Study Dark themes, with a `Protection Mode` opt-in card on `OnboardingScreen`.
