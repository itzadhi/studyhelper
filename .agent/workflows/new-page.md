---
description: Add a new Flutter page matching StudyHelper's design system and architecture
---
1. Read `docs/DESIGN.md` and `docs/PRINCIPLES.md` to confirm tokens, typography, and component reuse.
2. If native Android data or actions are needed, update the Pigeon schema (`pigeons/studyhelper_api.dart`), regenerate bindings, and implement the Kotlin handler.
3. Create the feature folder under `lib/features/<feature_name>/`:
   - `presentation/<feature_name>_screen.dart`
   - `application/<feature_name>_controller.dart` (Riverpod provider)
4. Compose the UI from shared widgets (`StatCard`, `GoalBar`, `PillNav`, `BlockCard`, `StreakCard`, `ChartCard`) and `AppTheme` tokens—never hardcode colors or radii.
5. Register the route in `lib/app/router.dart` (`go_router`).
6. Add widget/unit tests under `test/features/<feature_name>/`.
7. Run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and `flutter test`.
8. Update `docs/CHANGELOG.md` and commit with a conventional commit message.
