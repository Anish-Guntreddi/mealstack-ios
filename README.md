# MealStack iOS

![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white) ![iOS 18+](https://img.shields.io/badge/iOS-18%2B-000000?logo=apple&logoColor=white) ![Xcode 26](https://img.shields.io/badge/Xcode-26-1575F9?logo=xcode&logoColor=white) ![Tests](https://img.shields.io/badge/tests-13%20passing-3FB950) ![SwiftUI](https://img.shields.io/badge/SwiftUI-blue)

Save recipes, plan the week, auto-generate the grocery list — with pantry-aware
quantities. Fully offline.

## Screenshots

| Recipes | Recipe | Cooking mode | Groceries |
|---|---|---|---|
| <img src="screenshots/01-recipes.png" width="200" alt="Recipes"> | <img src="screenshots/02-recipe-detail.png" width="200" alt="Recipe"> | <img src="screenshots/03-cooking-mode.png" width="200" alt="Cooking mode"> | <img src="screenshots/04-groceries.png" width="200" alt="Groceries"> |

## Features
- Recipes with structured ingredients (quantity + fixed unit set) and steps
- Weekly planner: 7 days × breakfast/lunch/dinner, recipe picker per slot
- Grocery list aggregated across the next 7 days of planned meals:
  dedupes by name+unit (case/whitespace-insensitive), sums quantities,
  then subtracts pantry stock (fully covered items drop, partial keep remainder)
- Pantry tracking with add/edit/delete
- Cooking mode: step-by-step large type, progress, screen-awake (idle timer off)
- Local reminder per planned meal at a sensible default time
- Check-off grocery items + plain-text ShareLink export

## Stack
Swift 6 (default MainActor isolation) · SwiftUI · SwiftData · UserNotifications.
iOS 18.0+, no third-party deps.

## The tested core: GroceryEngine
- Merge identity = lowercased trimmed name + unit; **no cross-unit conversion**
  (the PRD's "keep units simple in v1" decision, enforced by tests)
- Pantry stock is consumed once across duplicates (no double counting)
- End-to-end test pins the seeded week: pasta ×2 → 500 g spaghetti → minus
  250 g pantry → 250 g on the list; olive oil fully covered → absent

## Build & run
```sh
cd MealStack
xcodegen generate
xcodebuild -project MealStack.xcodeproj -scheme MealStack \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
open MealStack.xcodeproj
```
First launch seeds 6 recipes, a planned week, and overlapping pantry stock so the
aggregation + subtraction math is visible immediately.

## Verification
- 13 unit tests: aggregation (sum/case/units/sorting/edge inputs), pantry
  subtraction (full/partial/unit-mismatch/shared stock), display formatting,
  seeded end-to-end math
- 2 XCUITest smoke tests: four tabs with seeded data; recipe detail → cooking
  mode step navigation
- SMOKE.md: manual checklist (pantry math visibility, cooking mode screen-awake,
  reminders)
