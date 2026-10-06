# TODO

Findings from a full read-through of the repo on 2026-10-06 (branch `feat/live-refresh-reminders`, commit `5fc694f`).

The findings come from reading the code and, where noted, the Garmin API docs. The project was afterwards compiled with SDK 9.2.0 for `fr57042mm` (results in `CLAUDE.md`), but nothing has been run in the simulator or on a watch. Items marked **verify** depend on runtime behavior that reading and compiling cannot settle.

Ordered by impact within each section.

## Functional gaps

### 1. Reminders never fire
`manifest.xml:13`, `source/model/RemindersStore.mc`

Reminders can be created, edited, toggled and deleted, but nothing schedules them. The manifest has no permissions and there is no background service, so the "Reminders" menu promises something the app does not do.

What the Garmin docs say about the route to making them work:
- Needs the `Background` permission and a `(:background)` service delegate returned from `getServiceDelegate()`.
- `Background.registerForTemporalEvent(Moment)` holds only one registration at a time, and events cannot be closer than 5 minutes apart. So the app must register the *next* enabled reminder and re-register after each one fires and after every edit.
- The service calls `Background.requestApplicationWake(message)`, which shows a system prompt to open the app. The docs do not say a background process can vibrate on its own, so a silent buzz-only reminder may not be possible. **verify**
- The 5-minute minute picker already fits the 5-minute constraint. Two reminders at the same time, or 5 minutes apart, need a defined behavior.

Until this exists, either hide the menu entry or label it as not yet active.

### 2. A hide/show cycle restarts the workout from the beginning
`source/views/WorkoutView.mc:30-37`, `source/model/WorkoutEngine.mc:38-47`

`onHide` stops the engine and `onShow` calls `start()`, which always enters phase 0 and resets `startedAt`. If anything covers the workout view and then goes away, the user is silently sent back to the READY countdown several minutes into a session.

Whether system overlays (notifications, alerts) trigger `onHide`/`onShow` on the FR570 is the open question. **verify** on device with a phone notification mid-workout.

Fix: make `start()` resume if `phaseIndex > 0`, or split into `start()` / `pause()` / `resume()`. Stopping the timer belongs in the delegate's back handler, which already calls `abandon()`.

### 3. Long sessions may be cut off by the system
`source/model/WorkoutEngine.mc`

The design relies on the app staying in the foreground with the screen asleep for up to 12 minutes. Some Garmin devices return to the watch face after a period without input unless an activity is recording. If the FR570 does this, Intermediate and Advanced cannot complete hands-free. **verify** by running Advanced on the watch without touching it.

If it does time out, an `ActivityRecording` session (already on the README roadmap for Garmin Connect sync) is the usual way to keep an app alive.

## Bugs and incorrect behavior

### 4. "+ Add reminder" saves before the user chooses anything
`source/views/RemindersDelegate.mc:12-16`

Tapping Add writes a 09:00 enabled reminder to storage, then opens the editor. Backing out leaves it there, and tapping Add again creates duplicates. There is also no cap on the number of reminders.

Fix: go straight to the hour picker and only call `RemindersStore.add` when a minute is chosen. Reject or merge a time that already exists.

### 5. Time editing commits in two halves
`source/views/HourPickerView.mc:37`, `source/views/MinutePickerView.mc:37`

Picking an hour writes it to storage immediately. Backing out of the minute list leaves the new hour paired with the old minute. Carry the hour to `MinutePickerDelegate` in memory and write once.

### 6. Advanced preset is 12 minutes, documented as 11
`source/model/Preset.mc:90`, `README.md:20`

Actual totals including the 3 s countdown and rest breaks: Beginner 128 s, Intermediate 323 s, Advanced 723 s (12:03). The preset menu correctly shows "12 min"; the code comment and README say "~11 min". The README table also omits the 15 s rest in Beginner and the rest before the fast set in the other two.

### 7. Progress ring does not track time
`source/model/WorkoutEngine.mc:77-83`

Progress is phase index over phase count, and every phase counts the same regardless of length. In Beginner the fast reps are 20 of 42 phases but 20 of 128 seconds, so the ring crawls to about half over the first 108 seconds, then fills the rest in the last 20. Compute elapsed seconds over `preset.totalDuration()` instead.

### 8. Tick counting drifts from wall-clock time
`source/model/WorkoutEngine.mc:85-95`

Each timer callback subtracts one second. Any late callback permanently lengthens the session, and the cues are the product. History already records wall-clock duration, so drift would show up there as sessions longer than the nominal total. Deriving the phase from `Time.now()` or `System.getTimer()` against a start timestamp would remove it. Low priority unless history shows noticeable overrun. **verify**

### 9. About screen uses fixed pixel offsets
`source/views/AboutView.mc:23-38`

The two tagline lines sit 20 px apart (`h/2 + 10` and `h/2 + 30`). The FR570 42 mm is a 390 x 390 AMOLED, where `FONT_TINY` is likely taller than 20 px, so the lines may touch or overlap. Space them with `dc.getFontHeight()`. **verify** in the simulator.

### 10. Progress arc passes negative angles
`source/views/WorkoutView.mc:117-120`

`endDeg` is `90 - 360 * fraction`, which is negative once the ring is more than a quarter full. The `drawArc` docs describe 0 to 270 and say nothing about negatives. It presumably works since the workout UI shipped, but `(endDeg + 360) % 360` costs nothing. **verify**

### 11. History is not validated on read
`source/model/HistoryStore.mc:30-36`

`RemindersStore.all()` type-checks what it reads; `HistoryStore.all()` returns whatever is in storage and `HistoryView` then calls `.format()` and string concatenation on it. Apply the same `instanceof` narrowing. Likewise `RemindersStore.all()` checks `h` and `m` but not that `on` is a Boolean.

## UX

- **No confirmation on Back during a workout** (`WorkoutDelegate.mc:16`). One accidental press discards up to 12 minutes with nothing recorded. Add a `WatchUi.Confirmation`, or record abandoned sessions; the unused `WorkoutAbandoned` string suggests that was planned.
- **No pause.** Related to item 2; the same engine change enables both.
- **Pickers open at 00.** `HourPickerView` and `MinutePickerView` do not call `setFocus()` on the current value, so changing 21:30 means scrolling from the top.
- **Rebuilding a menu on every `onShow` likely resets scroll position** (`RemindersView.mc:51`, `ReminderEditView.mc:50`). Returning from the editor would jump the list to the top. `Menu2.updateItem()` changes one row in place. It also means the list is built twice on first open. **verify**
- **Reminder list is in insertion order**, not time order. The store comment says the UI "may sort"; it does not.
- **Completion screen shows only "Done!"**. Preset name and duration are already in hand.
- **Times are always 24-hour** in history and reminders, ignoring `System.getDeviceSettings().is24Hour`. History dates have no year.
- **No way to clear history.** `HistoryStore.clear()` exists but nothing calls it.

## Device support

- **Forerunner 570 47 mm.** Garmin's compatible-devices list has both a 42 mm (390 x 390) and a 47 mm (454 x 454) model. The manifest targets only `fr57042mm`, and commit `c5d3c78` dropped `fr57047mm` as an invalid id. Find the correct 47 mm product id in the SDK Manager, or confirm that one id covers both. As it stands a 47 mm owner may not be able to install. **verify**
- **Launcher icon** is an 80 x 80 placeholder. The compiler reports that `fr57042mm` wants 54 x 54 and rescales it on every build. Replace the artwork at 54 x 54.

## Project health

- **No tests.** `Preset` and `WorkoutEngine` are pure logic and suit Connect IQ's `(:test)` unit tests: total durations, phase order, rest ≥ hold, the engine reaching DONE after exactly `totalDuration()` ticks. The engine would need the timer and vibration made injectable or guarded.
- **The code is not strict-clean, and the type-check level is not in the repo.** It builds at levels 0 to 2 and fails at level 3 with 187 errors (43 untyped parameters, 36 untyped returns, 20 untyped members, and the type-inference failures that follow from them). Pin the level the project actually passes in `monkey.jungle` so it does not depend on editor settings (`project.typecheck` is the property as I remember it; confirm against the SDK docs). Reaching level 3 means annotating every function and field: mechanical, and it would also clear the 20 container-access warnings seen at level 1.
- **No CI.** A GitHub Action that compiles for `fr57042mm` would have caught those same failures before merge. It needs the SDK and a throwaway signing key.
- **No LICENSE file.**
- **19 local branches are already merged into `main`**, with matching remotes. Safe to prune.
- **`.gitignore:16`** un-ignores `.vscode/settings.example.json`, which does not exist. Add the file (it would document `monkeyC.developerKeyPath`) or drop the line.

## Docs and dead code

- `README.md`: says to pick `fr57042mm` or `fr57047mm` (line 84); feature list, project tree and roadmap omit reminders; duration table per item 6.
- Stale header comments: `MainMenuView.mc:4` (lists three menu items, there are four), `WorkoutCompleteView.mc:6` ("History persistence will be wired up in feat/history", done long ago), `ReminderEditView.mc:6` (mentions `TimePickerView`, which was deleted).
- Unused: string `WorkoutAbandoned`, `WorkoutEngine.isRunning()`, `HistoryStore.clear()`, and `using Toybox.Lang` in files that never reference `Lang`.
- `AboutView.mc:33,40` hard-codes the tagline instead of using `strings.xml`.
- `formatDuration` exists twice with different behavior (`HistoryView.mc:46`, `PresetSelectView.mc:24`).

## Checked and fine

- The `while (deleteItem(0) != null) {}` loop on the current branch terminates: the docs give the return as `true` or `null` when out of bounds, never `false`.
- Workout completion is recorded exactly once (`saved` flag), and the engine stops its timer before the view switches.
- Vibration is guarded with `Attention has :vibrate`, and the longest pattern (5 profiles) is short.
- History is capped at 50 and newest-first as documented.
