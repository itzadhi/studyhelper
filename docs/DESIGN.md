# StudyHelper Design System (`DESIGN.md`)

## Aesthetic Direction
- **Layout & Structure:** Soft rounded cards, pill navigation, generous whitespace, and playful-yet-calm hierarchy.
- **Dark Theme (Default — "Study" Mood):** Deep charcoal / warm espresso-black backgrounds, warm off-white text, thin/light display typography, muted pastel-glow accents, subtle 1dp borders.
- **Light Theme (Pastel Calm):** Soft off-white canvas, pastel lavender/sky-blue/blush-pink cards, crisp dark ink text.
- **Original Mascots & Logo:** Custom vector illustrations (e.g., *Lumi* the calm study lantern/owl-sprout character, *Cloudy* the sleeping night cloud, *Sprout* the focus buddy) drawn in Flutter `CustomPainter` / SVG—never copied from third-party apps.

## Color Tokens

### Dark ("Study" Aesthetic)
| Token | Hex | Usage |
|---|---|---|
| `bgCanvas` | `#12100E` | Main scaffold background |
| `bgSurface` | `#1C1917` | Elevated cards & sheets |
| `bgSurfaceAlt` | `#25211E` | Secondary containers / inputs |
| `textPrimary` | `#F5EFEA` | Headings & primary numbers |
| `textSecondary` | `#A89F96` | Subtitles & axis labels |
| `accentLavender` | `#C7B8EA` | Cooldown / Overnight card glow |
| `accentSky` | `#9EC5E8` | Daily goal / Detox chart glow |
| `accentBlush` | `#EBB4C0` | Anti-doom scrolling card glow |
| `accentMint` | `#A8D5BA` | Granted / Active state |
| `borderSubtle` | `#2E2925` | 1px card & pill borders |

### Light (Pastel Calm)
| Token | Hex | Usage |
|---|---|---|
| `bgCanvas` | `#F7F6FA` | Main scaffold background |
| `bgSurface` | `#FFFFFF` | Elevated cards & sheets |
| `bgSurfaceAlt` | `#EFEBF7` | Secondary containers |
| `textPrimary` | `#18161B` | Headings & primary numbers |
| `textSecondary` | `#6B6573` | Subtitles & axis labels |
| `accentLavender` | `#D7C4F8` | Cooldown / Overnight card fill |
| `accentSky` | `#9ED2F6` | Daily goal / Detox chart fill |
| `accentBlush` | `#FBC4D0` | Anti-doom scrolling card fill |
| `accentMint` | `#B5E5C8` | Granted / Active state |
| `borderSubtle` | `#E4DFEC` | 1px card & pill borders |

## Radii & Spacing
- **Spacing grid:** `4, 8, 12, 16, 20, 24, 32` dp
- **Card radius:** `24.0` dp (`AppRadii.card`)
- **Hero header radius:** `32.0` dp (`AppRadii.hero`)
- **Pill / Chip radius:** `999.0` dp (`AppRadii.pill`)
- **Small tile radius:** `16.0` dp (`AppRadii.tile`)

## Typography
- **Display / Hero:** Light-to-Regular weight (`w300`–`w400`), tight letter-spacing (`-0.5`), calm editorial feel.
- **Numbers / Metrics:** `w600`, `tabularFigures` enabled for live countdowns and streaks.
- **Body:** `14sp`–`16sp`, `w400`, line-height `1.4`.

## Reusable Components (`lib/shared/widgets/`)
1. `StatCard`: Rounded metric card (e.g., Usage `5 min`, Block `5 min`) with icon badge and tabular value.
2. `GoalBar`: Pill-shaped interactive prompt bar ("Choose a goal") with trailing circular action arrow.
3. `PillNav`: Floating 3-tab pill navigation bar (Home, Stats, Settings/Profile).
4. `BlockCard`: Tinted pastel/glow feature card with title, optional countdown chip, illustration slot, and action arrow.
5. `StreakCard`: Full-width card for Overnight Block + Night Streak counter.
6. `ChartCard`: "Your Time Detoxed" card with large total (`1h13 today`) and `fl_chart` smooth area chart (`0h`–`4h` axis).
