# TODO

What is left after the sweep on branch `feat/todo-sweep` (2026-10-06), which worked through the earlier review findings.

State of verification: the project compiles at strict type-check level with zero warnings on SDK 9.2.0 for `fr57042mm`, the 16 unit tests pass in the simulator, and the app starts in the simulator without error output. No screen has been driven by hand in the simulator, and nothing has run on a watch. Items marked **verify** are new or changed behavior that only a manual run can settle.

## Needs a manual run

### 1. Reminders have never been seen firing
`source/model/ReminderScheduler.mc`, `source/ReminderService.mc`

The scheduling path is implemented (Background permission, one temporal event for the next enabled reminder, re-registered after each event and each edit). Only `nextFireTime()` is unit-tested. **verify**:
- In the simulator, add a reminder, close the app, and trigger the event from the Simulation menu's background events entry. Expect the "open app?" prompt with "Time for a session".
- On the watch, that a reminder fires at the set time, and that the next one fires without opening the app in between. This depends on `Background.registerForTemporalEvent` being callable from the service; the docs do not say either way.
- Whether the system prompt vibrates on its own. A background process cannot vibrate, so if the prompt is silent the reminder is easy to miss.

Known limits: on a daylight-saving change day a reminder is an hour off once; a reminder set for less than a minute ahead first fires the next day.

### 2. Workout lifecycle under overlays
`source/views/WorkoutView.mc`

A hide/show cycle no longer restarts the workout: `onHide` pauses, `onShow` resumes from the same second and repeats the phase cue. Still open is whether system overlays (phone notification, alert) trigger `onHide`/`onShow` on the FR570. If they do, each one now pauses the session briefly, which may or may not be what you want. **verify** with a phone notification mid-workout.

### 3. Long sessions may be cut off by the system
`source/model/WorkoutEngine.mc`

Unchanged. The design relies on the app staying in the foreground with the screen asleep for up to 8 minutes. Some Garmin devices return to the watch face after a period without input unless an activity is recording. **verify** by running Advanced on the watch without touching it.

If it does time out, an `ActivityRecording` session is the usual way to keep an app alive. It was not added speculatively because it needs another permission and makes sessions show up in Garmin Connect.

### 4. Stop prompt pops the right views
`source/views/WorkoutDelegate.mc`

Back during a workout pushes a `WatchUi.Confirmation`. On "yes", `onResponse` abandons the engine and calls `popView` once, expecting the prompt to pop itself and that call to remove the workout view. **verify** that this lands on the preset list, not on a dead workout screen or the main menu.

### 5. Menu behavior
- Time entry is custom-drawn (`source/views/TimePickerView.mc`), modelled on a photo of the watch's alarm time screen. Only the stepping is unit-tested, and the view opens in the simulator without error output; its look and input have not been checked by the developer tooling. **verify** in the simulator and on the watch: the layout matches the alarm screen (title, time centred, line under the active part, neighbours above and below, green check at the start button); up / swipe down / tap above goes to the value shown above and down / swipe up / tap below to the one below; start or a tap on the time moves from hour to minute and then saves; back steps from minute to hour, then discards. There is no hold-to-repeat, which is why minutes move in 5-minute steps. The picker is always 24-hour while the reminder list follows the watch setting ("9:05 PM").
- `RemindersView` uses `updateItem` and `ReminderEditView` uses `setSubLabel` instead of rebuilding, to keep the scroll position. **verify** rows redraw after an edit or toggle and the list does not jump.
- A duplicate time on edit is rejected with a toast where `WatchUi.showToast` exists. **verify** the toast shows.
- Select pauses the workout. **verify** that a screen tap also maps to select on the FR570.

### 6. Drawing
- About and completion screens are laid out from `dc.getFontHeight()`. **verify** line spacing on the 390 x 390 screen. The completion screen now has three lines (Done!, preset name, "N workouts in total"); **verify** the last one fits the width.
- The progress arc's end angle is now normalised to 0..359 and a full ring is drawn as a circle. **verify** it fills clockwise from 12 o'clock through the whole session.
- 12-hour watches show times as "9:05 PM". **verify** the reminder and history rows fit.

### 7. Cue timing on device
The engine now derives phases from elapsed time, so late callbacks no longer lengthen a session. **verify** that the 1-second fast reps feel evenly spaced on the watch; a callback more than about 100 ms early or late shifts a single cue.

### 8. Hold pulse during a squeeze
`source/model/Haptics.mc`, `source/model/WorkoutEngine.mc`

Each second of a squeeze after the first gets a 100 ms pulse at 40% (`Haptics.holdPulse()`), between the full-strength cues at the phase changes. Only the "which seconds" rule is unit-tested. **verify** on the watch:
- That the pulse is felt, and that one per second reads as pulsing. If not, lengthen `HOLD_PULSE_MS` or play two per second.
- That the phase-change cues (100%, relax 70%) stand out against it. The duty cycle is a request to the motor; the FR570 may not resolve it finely.
- That a hold pulse does not cut off or blur the cue before or after it. A new `Attention.vibrate` call presumably replaces one still playing; the squeeze cue (250 ms) ends well before the first pulse.

## Device support

- **Forerunner 570 47 mm.** The SDK docs list `fr57047mm` as a device id, so the id is right. The compiler reports it as "Invalid device id" only because that device profile is not installed here (`Devices/` holds just `fr57042mm`). Install the 47 mm profile in the SDK Manager, add the product to `manifest.xml`, and run the app in the simulator at 454 x 454.
- **Launcher icon** has not been seen in the watch's app list, in the simulator or on a device. Check that it reads at 54 x 54 on the AMOLED and that the launcher does not crop or mask the disc.

## Project health

- **CI is unproven.** `.github/workflows/build.yml` uses `matco/action-connectiq-tester` with `fr57042mm`. It has not run yet; confirm the image ships that device on the first push.
- **No LICENSE file.** Deliberately skipped for now.
- **Remote branches.** Merged local branches were pruned; their 19 counterparts on `origin` are still there. Local and remote `fix/picker-values-index` is not merged into `main` (one commit, `765f6f0`) and was left alone.
- **Engine tests cover the state machine only.** `start()` / `pause()` / the timer and vibration calls are not under test.
