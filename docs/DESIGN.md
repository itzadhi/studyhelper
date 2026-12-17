# StudyHelper Design System (`DESIGN.md`)

## Aesthetic Direction
- **Layout & Structure:** Reference-matched rounded cards (`28dp`), `32dp` header bottom radius, flat pastel cards in Light mode, floating capsule bottom nav (`PillNav`), and mixed-weight geometric headings.
- **Dark Theme (Default — "Study" Mood):** Warm charcoal/espresso-black (`#14100F`), `#1E1917` surface, `#2A2321` surface-high, warm off-white text (`#F2EAE4`), muted secondary (`#A89D96`), `#332B28` divider, deep tinted cards (`#3B2F55` lavender, `#4D2C38` pink, `#2D3459` periwinkle, `#1F3B4C` sky), `#B79BE0` primary accent, and radial glow behind header mascots.
- **Light Theme (Pastel Calm):** `#EFEFF4` canvas, `#FFFFFF` surface, `#1A1220` ink, flat pastel cards (`#D5B9F2` lavender, `#9ED1EA` sky, `#FFC1D1` pink, `#BFC6F2` periwinkle).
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
5. `PillNav`: Floating 3-tab capsule bottom nav (`Home`, `Stats`, `Settings`).
6. `StatCard`: `2dp` pastel-bordered Usage/Block selector card with circular clock badge.
7. `ChartCard`: `"Your Time Detoxed"` smooth area chart (`fl_chart`) with `0h, 1h, 2h, 4h` ascending right-side axis.
8. `MascotHeader`: Full-bleed header with right-anchored `MascotSvg` (`size: 136dp`, `right: -18dp`, `bottom: -10dp` or `54dp` above `GoalBar`), plus radial glow in Dark mode.
9. `DoodleBackground`: Theme-aware SVG line-art (`assets/illustrations/*_{light|dark}.svg`) anchored bottom-left behind card content:
   - `BlockCard` (`168dp` height): `size: 118dp`, `left: -14dp`, `bottom: -14dp`, opacity `0.42` (light) / `0.40` (dark).
   - `StreakCard` (`136dp` height): `size: 102dp`, `left: -10dp`, `bottom: -16dp`, opacity `0.42` (light) / `0.40` (dark).

## Protection Screen (`/protection`)
- Uses `AppColors` (`cardLavender`, `accentLavender`, `bgSurface`, `borderSubtle`, `textPrimary`, `textSecondary`), `AppRadii.card` (`28dp`), `AppRadii.pill`, and `AppSpacing` tokens for both Light and Study Dark themes, with a `Protection Mode` opt-in card on `OnboardingScreen`.
