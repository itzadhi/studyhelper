# UI Diff & Screen-Match Audit (`UI_DIFF.md`)

Side-by-side comparison against the 3-screen reference layout (Light) and the "Study" mood reference (Dark).

## 1. Design Tokens & Radii
- **Light Canvas:** `#EFEFF4` (was `#F7F6FA`).
- **Light Ink:** `#1A1220` (was `#18161B`).
- **Light Card Pastels:** Lavender `#D5B9F2`, Sky `#9ED1EA`, Pink `#FFC1D1`, Periwinkle `#BFC6F2` (was missing Periwinkle; cards reused Sky).
- **Card Radius:** `28.0dp` (was `24.0dp`), Hero bottom radius `32.0dp`, flat cards with minimal shadow.
- **Dark Mode ("Study" Mood):** Rebuilt from scratch with warm charcoal `#14100F` canvas, `#1E1917` surface, `#2A2321` surface-high, `#F2EAE4` warm off-white text, `#A89D96` secondary text, `#332B28` divider, deep tinted cards (`#3B2F55` lavender, `#4D2C38` pink, `#2D3459` periwinkle, `#1F3B4C` sky), `#B79BE0` primary accent, and `#F2EAE4` light circle-arrow buttons.

## 2. Screen 1 — Cooldown (`Control Your Scroll, Not Algorithms`)
- **Diff:** Header lacked the mixed-weight bold `"Your Scroll,"`, left avatar circle, and subtle gradient fade in dark mode; `Usage`/`Block` cards needed `2dp` pink/blue borders and top-left circular clock badges; `TickSlider` thumb needed a white ring + blue glow; `"5 Min"` needed extra-bold weight.
- **Fix:** Updated `MascotHeader`, `StatCard`, and `TickSlider` to match exact proportions and dark/light tokens.

## 3. Screen 2 — Home (`Daily check in`)
- **Diff:** Top-left avatar + centered `"Daily check in"` + circular filter button needed exact alignment; `"Block All Apps Now"` needed Periwinkle (`#BFC6F2` / `#2D3459`) instead of Sky; `FloatingPillNav` needed `#2A2321` dark capsule with `1dp` border and `#B79BE0` active circle.
- **Fix:** Updated `PastelCard`, `CircleArrowButton`, `TimerChip`, `FloatingPillNav`, and `HomeScreen`.

## 4. Screen 3 — Stats (`Your Time Detoxed`)
- **Diff:** Reference Screen 3 places the 3 quick-action cards + `App Monitoring` row above `"Your Time Detoxed"` (`1h13 today`), with a `CircleArrowButton` top-right, dashed horizontal grid, and ascending `0h, 1h, 2h, 4h` right-side axis.
- **Fix:** Updated `AreaChartCard` and `StatsTab` to include the top quick-action cards, `App Monitoring` row, `"Your Time Detoxed"` chart card, and **Last 7 Days** + **Today's Timeline (12h AM/PM)** below.
