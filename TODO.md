# TODO

What is left after the sweep on branch `feat/todo-sweep` (2026-10-06), which worked through the earlier review findings.

State of verification: the project compiles at strict type-check level with zero warnings on SDK 9.2.0 for every product in the manifest, the 16 unit tests pass in the simulator, and the app starts in the simulator without error output.

On 2026-10-06 a release build of branch `feat/more-devices` (commit `600bd7b`) was sideloaded onto a Forerunner 570 42 mm, the first run on a watch. Confirmed there by the owner:

- the vibration cues at phase changes, and the hold pulse felt and distinct from them;
- one press of the start button in the time picker moves from hour to minute, it does not save straight away;
- back during a workout, then "yes", lands on the preset list;
- Advanced (8 minutes) runs to the end without the watch dropping back to the watch face;
- a reminder fired at its set time;
- two reminders in a row both fired, with the first prompt declined and the app not opened in between;
- pause and resume with the start button, and "no" at the stop prompt, continue the workout;
- the screens look good. The owner was asked about the time picker's layout and input, the About and completion text fit, and the progress ring;
- the launcher icon reads well in the app list and is not cropped.

The overall report was "all looks and feels good". The items below were not named, so they stay open. Items marked **verify** are behavior that only a manual run can settle.

## Store release

The app is not in the Connect IQ Store yet. The owner considers the FR570 42 mm build ready. This section is the hand-over for the release; work through it top to bottom and delete what is done. The rules that outlast the release are in `CLAUDE.md` ("Release").

State on 2026-10-06: `main` holds everything meant for the first release (50 devices, launcher icons, 12:00 reminder default). `store/listing.md` has the listing text. Six screenshots are in `store/screenshots/`. No `.iq` has been exported, there is no cover image, nothing has been uploaded.

### Decisions the owner has to make first

Ask; do not assume.

- **Which watches the first release offers.** The store offers the app to every product in `manifest.xml`, and the export builds all of them. That is 50 watches, of which one (FR570 42 mm) has run on hardware and four more were opened in the simulator ("Device support" below). The choices are to ship all 50 as they are, to ship them after the simulator pass listed under "Device support", or to cut the manifest for 1.0 to the watches that have been looked at and add the rest in an update. The listing text has to match the choice.
- **Version number.** Nothing in the repo carries one; it is typed into the upload form. `store/listing.md` assumes 1.0.0.
- **Who uploads.** The upload needs the owner's Garmin developer login. Either the owner fills in the form from `store/listing.md`, or drives it with an agent in the browser.

### Steps

1. **Back up the developer key** (`~/.garmin/developer_key`, PKCS#8 DER, never in the repo). Every later update has to be signed with the same key. Only the owner can do this; remind them, and do not copy the key anywhere yourself.
2. **Final check of `main`:** strict build with zero warnings for every product (one after another, see `CLAUDE.md`), unit tests green on `fr57042mm`.
3. **Export the store package.** In VS Code "Monkey C: Export Project", or:
   ```bash
   monkeyc -e -r -f monkey.jungle -o bin/garmin-kegel.iq -y ~/.garmin/developer_key -w
   ```
   No `-d`: the package holds one build per product, so every device profile in the manifest must be installed. `-e` is "create an application package" and `-r` strips debug information, per `monkeyc -h`. This command has not been run yet, so expect to adjust it; it compiles 50 products and will take a while. `*.iq` is gitignored.
4. **Screenshots: done.** Six 390 x 390 simulator captures of the FR570 42 mm are in `store/screenshots/`, taken by the owner: preset list, squeeze, relax, completion, reminders, history. Upload them in file-name order. Retake the affected one if a screen changes before release.
   - If more are needed: an agent cannot drive the simulator on this machine unless Terminal is enabled under Accessibility and under Screen & System Audio Recording in System Settings. For a history worth showing, add a few lines to `KegelApp.getInitialView` that write a dozen entries to the `history` key and a matching `total`, build that to a throwaway `.prg` outside the repo, run it once in the simulator, then run the normal build. Storage is kept per app id, so the entries stay. Do not commit the seeding code.
5. **Cover image and any other artwork the form asks for.** Not made. The required sizes were not looked up; read them off the upload form. `tools/launcher_icon.py` draws the icon at any size and is the place to start.
6. **Bring `store/listing.md` in line** with the device decision and the version, and have the owner read the description once. It must stay free of medical claims: the app is an exercise timer.
7. **Upload as a beta first** at https://apps.garmin.com/developer (visible to the owner only), install it from the store onto the FR570 and run one workout and one reminder. This is the first time the store-signed build runs on a watch.
8. **Submit for publication.** Garmin reviews the app before it is public.
9. **Afterwards:** tag the released commit (`v1.0.0`), add the store link to `README.md`, and replace this section with a short "how to ship an update" note in `CLAUDE.md` if anything here turned out differently.

### Things the listing form will ask that the repo answers

- Category: Health & Fitness (assumed in `store/listing.md`).
- Permissions: `Background` only, used to show the reminder prompt.
- Data: everything stays in `Application.Storage` on the watch. No network, no phone app, no Garmin Connect activity. If a privacy policy is asked for, that is its whole content.
- Languages: English only.
- Price: free; there is no payment code.

## Needs a manual run

### 1. Reminders: what is still open
`source/model/ReminderScheduler.mc`, `source/ReminderService.mc`

On the FR570 42 mm a reminder fires at its set time, and the next one fires without the app being opened in between, so the service can register the following event itself. Only `nextFireTime()` is unit-tested. **verify**:
- Whether the system prompt vibrates on its own. A background process cannot vibrate, so if the prompt is silent the reminder is easy to miss.

Known limits: on a daylight-saving change day a reminder is an hour off once; a reminder set for less than a minute ahead first fires the next day.

### 2. Workout lifecycle under overlays
`source/views/WorkoutView.mc`

A hide/show cycle no longer restarts the workout: `onHide` pauses, `onShow` resumes from the same second and repeats the phase cue. Still open is whether system overlays (phone notification, alert) trigger `onHide`/`onShow` on the FR570. If they do, each one now pauses the session briefly, which may or may not be what you want. **verify** with a phone notification mid-workout.

### 3. Menu behavior
- Time entry is custom-drawn (`source/views/TimePickerView.mc`), modelled on a photo of the watch's alarm time screen. Only the stepping is unit-tested. On the FR570 the start button moves from hour to minute as intended, and the owner found the layout and input good. Not confirmed one by one: swipes and taps as alternatives to the buttons, and back stepping from minute to hour before discarding. There is no hold-to-repeat, which is why minutes move in 5-minute steps. The picker is always 24-hour while the reminder list follows the watch setting ("9:05 PM").
- `RemindersView` uses `updateItem` and `ReminderEditView` uses `setSubLabel` instead of rebuilding, to keep the scroll position. **verify** rows redraw after an edit or toggle and the list does not jump.
- A duplicate time on edit is rejected with a toast where `WatchUi.showToast` exists. **verify** the toast shows.
- Select pauses the workout. **verify** that a screen tap also maps to select on the FR570.

### 4. Drawing
- The About and completion screens and the progress ring look good on the FR570 42 mm. Other screen sizes are under "Device support".
- 12-hour watches show times as "9:05 PM". **verify** the reminder and history rows fit.

### 5. Cue timing on device
The engine now derives phases from elapsed time, so late callbacks no longer lengthen a session. **verify** that the 1-second fast reps feel evenly spaced on the watch; a callback more than about 100 ms early or late shifts a single cue.

## Device support

The manifest lists 50 round AMOLED watches (360, 390, 416, 454 and 466 px). State of verification for the 49 added on branch `feat/more-devices`: each compiles at strict with zero warnings; the unit tests pass in the simulator on `fr265s`, `fr265`, `fr965`, `fenix9pro51mm`, `venu3`, `venu`, `d2air` and `instinct3amoled45mm`; the app starts without error output on `fenix9pro51mm`, `fr57047mm`, `fr265s`, `epix2`, `venu2s`, `venu`, `d2air` and `instinctcrossoveramoled`. No screen has been looked at on any of them, and none has run on a watch. **verify**, one device per screen size at least:

- **Workout screen.** The phase label must clear the countdown. Where the profile gives font metrics the countdown font is 32 to 36 % of the screen width (32 % on the FR570) and the label has room. 23 profiles (epix Gen 2, MARQ Gen 2, Venu 1 / 2, vívoactive 5, Approach, Descent, D2 Air / Mach 1, Instinct 3) use bitmap fonts with no metrics in the profile. Four of them were opened in the simulator on 2026-10-06: `epix2` and `instinct3amoled45mm` were judged to look good, and `venu2` and `vivoactive5` were passed over without a problem being reported. Which screens were looked at was not recorded. The other bitmap-font families (MARQ Gen 2, Approach, Descent, D2, first Venu) have not been opened.
- **Start button without a select behavior** (`venu`, `d2air`, `d2airx10`): `onKey` forwards `KEY_ENTER` to `onSelect` in the time picker, the workout and the completion screen. Check that the button confirms / pauses there. On the FR570 42 mm, where the button does map to select, one press acts once.
- **Time picker's start-button hint.** The green arc sits at 30 degrees on every watch. The profiles put the button at 27 to 33 degrees on most, but at about 21 on `fr57047mm`, `fr970` and the Instinct 3 AMOLED watches and 24 on `fr965`, where the arc will sit toward the upper end of the button. The Instinct 3 AMOLED watches have no touch screen, so the picker is buttons only there.
- **Time picker's title glow** uses the FR570's menu title colour. Other watches draw their own menus differently; check it does not look out of place.
- **Touch-first watches** (Venu, vívoactive, D2 Air, Approach S50): any tap during a workout pauses it. Check this does not happen by accident against a sleeve.
- **Launcher icon.** The 54 px original reads well and is not cropped on the FR570 42 mm. The other six sizes, redrawn by `tools/launcher_icon.py`, have not been seen in any watch's app list.
- **Vibration strength** differs by motor. The 40 % hold pulse is felt and distinct from the full-strength cues on the FR570 42 mm; on every other watch family it has to be felt. If it is lost, lengthen `HOLD_PULSE_MS` or play two per second.
- **Long sessions.** The app stays in the foreground through the 8-minute Advanced preset on the FR570 42 mm. Other watches may return to the watch face after a period without input. If one does, an `ActivityRecording` session is the usual way to keep an app alive; it needs another permission and makes sessions show up in Garmin Connect.

Not supported yet:

- **Round MIP watches** (fēnix 6 / 7, fēnix 8 / 9 Solar, Forerunner 245 / 255 / 955, Enduro; 208 to 280 px, 64 colours). The ring glow and the time picker's title glow are RGB gradients and will band; the small screens need a font and spacing check. The Solar profiles of the fēnix 8 and 9 are installed.
- **Rectangular watches** (Venu Sq 2, Venu X1) need layout work: the time picker's bezel hint assumes a round screen.
- **Venu Mercedes-Benz Collection** (`venud`): same hardware as the first Venu; its profile is not installed.
- Watches without a vibration motor (Edge, handhelds) are left out on purpose.

## Project health

- **CI covers one device.** `.github/workflows/build.yml` uses `matco/action-connectiq-tester` with `fr57042mm` and has been green on every PR since #24. It builds for that one device only, so a break on another product (a missing launcher icon line, for instance) is not caught there.
- **No LICENSE file.** Deliberately skipped for now.
- **Remote branches.** Merged local branches were pruned; their 19 counterparts on `origin` are still there. Local and remote `fix/picker-values-index` is not merged into `main` (one commit, `765f6f0`) and was left alone.
- **Engine tests cover the state machine only.** `start()` / `pause()` / the timer and vibration calls are not under test.
