# MealStack — Manual Smoke Checklist

Run on iPhone 17 Pro simulator (iOS 26.2), fresh install for step 1.

## 1. First launch & seed data
- [ ] Recipes tab lists 6 seeded recipes with summaries; search filters by recipe
      AND ingredient name (try "garlic").
- [ ] Planner shows a populated week (oats, pasta, stir-fry, shakshuka, tacos, salads).
- [ ] Pantry lists 5 items (olive oil, spaghetti, rice, cumin, honey).

## 2. Plan week → generate list → check pantry math (the headline gate)
- [ ] Groceries tab: header counts items and planned meals for the next 7 days.
- [ ] AGGREGATION: pasta is planned twice (500 g spaghetti total);
      with "Subtract pantry stock" ON, Spaghetti shows **250 g**
      (500 needed − 250 in pantry).
- [ ] Olive oil does NOT appear (pantry fully covers it).
- [ ] Toggle "Subtract pantry stock" OFF: Spaghetti becomes 500 g and Olive oil
      appears — the math is visible and correct.
- [ ] Check off an item: strikethrough; ShareLink exports only unchecked items.

## 3. Recipes
- [ ] Open "Weeknight Tomato Pasta": ingredients with quantities, numbered steps,
      always-visible "Start Cooking" bar.
- [ ] Edit recipe: add an ingredient row, save, detail reflects it; grocery list
      updates accordingly.

## 4. Cooking mode
- [ ] Start Cooking: full-screen "Step 1 of 5" with large type; Next/Previous
      navigate with animation; Finish closes.
- [ ] Screen stays awake while cooking mode is open (idle timer disabled).

## 5. Planner editing
- [ ] Add a meal to an empty slot via "Add" → recipe picker.
- [ ] Swipe to remove a planned meal; grocery list updates.
- [ ] Week chevrons navigate; planned meals stay attached to their dates.

## 6. Reminders
- [ ] Allow notifications on first launch.
- [ ] Plan a dinner for tomorrow → a reminder is scheduled for 5:00 PM that day
      (verify in-app by waiting, or trust the unit-tested scheduling path and
      check Settings → Notifications shows MealStack authorized).

## Known limitations
- No cross-unit conversion: "1 cup milk" and "150 ml milk" stay separate lines (by design, v1).
- Reminder times are fixed per meal type (8:00 / 11:30 / 17:00).
