# TODO

What is left after the sweep on branch `feat/todo-sweep` (2026-10-06), which worked through the earlier review findings.

State of verification: the project compiles at strict type-check level with zero warnings on SDK 9.2.0 for `fr57042mm`, the 16 unit tests pass in the simulator, and the app starts in the simulator without error output. On 2026-10-06 a release build of branch `feat/more-devices` (commit `600bd7b`) was sideloaded onto a Forerunner 570 42 mm and reported as "all looks and feels good". Which of the items below were exercised was not recorded, so none has been struck on that basis; reminders firing and an untouched 8-minute session in particular should not be assumed covered. Items marked **verify** are new or changed behavior that only a manual run can settle.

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

The manifest lists 50 round AMOLED watches (360, 390, 416, 454 and 466 px). State of verification for the 49 added on branch `feat/more-devices`: each compiles at strict with zero warnings; the unit tests pass in the simulator on `fr265s`, `fr265`, `fr965`, `fenix9pro51mm`, `venu3`, `venu`, `d2air` and `instinct3amoled45mm`; the app starts without error output on `fenix9pro51mm`, `fr57047mm`, `fr265s`, `epix2`, `venu2s`, `venu`, `d2air` and `instinctcrossoveramoled`. No screen has been looked at on any of them, and none has run on a watch. **verify**, one device per screen size at least:

- **Workout screen.** The phase label must clear the countdown. Where the profile gives font metrics the countdown font is 32 to 36 % of the screen width (32 % on the FR570) and the label has room. 23 profiles (epix Gen 2, MARQ Gen 2, Venu 1 / 2, vívoactive 5, Approach, Descent, D2 Air / Mach 1, Instinct 3) use bitmap fonts with no metrics in the profile. Four of them were opened in the simulator on 2026-10-06: `epix2` and `instinct3amoled45mm` were judged to look good, and `venu2` and `vivoactive5` were passed over without a problem being reported. Which screens were looked at was not recorded. The other bitmap-font families (MARQ Gen 2, Approach, Descent, D2, first Venu) have not been opened.
- **Start button without a select behavior** (`venu`, `d2air`, `d2airx10`): `onKey` forwards `KEY_ENTER` to `onSelect` in the time picker, the workout and the completion screen. Check that the button confirms / pauses there, and that on a watch where the button does map to select (the FR570) one press still acts once, not twice.
- **Time picker's start-button hint.** The green arc sits at 30 degrees on every watch. The profiles put the button at 27 to 33 degrees on most, but at about 21 on `fr57047mm`, `fr970` and the Instinct 3 AMOLED watches and 24 on `fr965`, where the arc will sit toward the upper end of the button. The Instinct 3 AMOLED watches have no touch screen, so the picker is buttons only there.
- **Time picker's title glow** uses the FR570's menu title colour. Other watches draw their own menus differently; check it does not look out of place.
- **Touch-first watches** (Venu, vívoactive, D2 Air, Approach S50): any tap during a workout pauses it. Check this does not happen by accident against a sleeve.
- **Launcher icon** has not been seen in any watch's app list, in the simulator or on a device. Check that it reads on the AMOLED and that the launcher does not crop or mask the disc. The sizes other than 54 px are redrawn by `tools/launcher_icon.py`, not scaled.
- **Vibration strength** differs by motor. Whether the 40 % hold pulse stays distinguishable from the full-strength cues (item 8) has to be felt on each watch family.

Not supported yet:

- **Round MIP watches** (fēnix 6 / 7, fēnix 8 / 9 Solar, Forerunner 245 / 255 / 955, Enduro; 208 to 280 px, 64 colours). The ring glow and the time picker's title glow are RGB gradients and will band; the small screens need a font and spacing check. The Solar profiles of the fēnix 8 and 9 are installed.
- **Rectangular watches** (Venu Sq 2, Venu X1) need layout work: the time picker's bezel hint assumes a round screen.
- **Venu Mercedes-Benz Collection** (`venud`): same hardware as the first Venu; its profile is not installed.
- Watches without a vibration motor (Edge, handhelds) are left out on purpose.

## Project health

- **CI is unproven.** `.github/workflows/build.yml` uses `matco/action-connectiq-tester` with `fr57042mm`. It has not run yet; confirm the image ships that device on the first push. It builds for that one device only, so a break on another product (a missing launcher icon line, for instance) is not caught there.
- **No LICENSE file.** Deliberately skipped for now.
- **Remote branches.** Merged local branches were pruned; their 19 counterparts on `origin` are still there. Local and remote `fix/picker-values-index` is not merged into `main` (one commit, `765f6f0`) and was left alone.
- **Engine tests cover the state machine only.** `start()` / `pause()` / the timer and vibration calls are not under test.
