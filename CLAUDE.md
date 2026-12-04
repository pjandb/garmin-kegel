# garmin-kegel

Vibration-only Kegel (pelvic floor) trainer for Garmin watches. Connect IQ `watch-app` written in Monkey C, ~1.9k lines including tests, no barrels. Two permissions: `Background`, for reminders, and `Fit`, for the optional "Save activity" setting.

- Target devices: the 50 round AMOLED watches in `manifest.xml` (360 to 466 px, API 3.2 to 6.0). `fr57042mm` is the device the app was designed on and the one to check first. A product needs its device profile installed (SDK Manager), or the compiler rejects it ("Invalid device id"). Round MIP and rectangular watches are not supported; do not add them without the layout and colour work noted in `TODO.md`.
- Launcher icon: each watch wants one size (`launcherIcon` in its profile's `compiler.json`), and any other gets rescaled with a compiler warning. `resources/` holds the 54 px icon; `monkey.jungle` adds `resources-launcher/<size>` to the resource path of every device that wants another size. `tools/launcher_icon.py` makes every size from `art/launcher_icon.png` (needs Pillow; `--from <drawing>` remakes that source from a one-colour drawing on white). The icon is a purple figure on a stool, on a transparent background like the watch's own activity icons; the owner chose that over a disc. A new product needs a line there unless it wants 54 px.
- `minApiLevel` 3.2.0, English only.
- Known bugs, gaps and unverified device behavior are tracked in `TODO.md`. Check it before starting work, and remove items as they are fixed.
- User setup, sideloading and preset tables live in `README.md`.
- Version 1.0.0 is in the Connect IQ Store (https://apps.garmin.com/apps/a04e4bfe-d961-4103-9db7-625867d39bd0), built from `b365f6f` (tag `v1.0.0`). How to ship an update is under "Release" below.

## Build and verify

The checks are a strict-level compile, the unit tests, and a manual run in the Connect IQ simulator. There is no lint config.

The normal workflow is VS Code with the Garmin Monkey C extension (`F5` / "Monkey C: Run App", "Monkey C: Build for Device", Test Explorer). With the SDK's `bin/` on `PATH`, the CLI equivalent is:

```bash
monkeyc -f monkey.jungle -d fr57042mm -o bin/garmin-kegel.prg -y <path/to/developer_key.der> -w
monkeydo bin/garmin-kegel.prg fr57042mm   # needs the simulator already running (`connectiq` starts it)

# unit tests (source/tests/, (:test) functions)
monkeyc -f monkey.jungle -d fr57042mm -o bin/garmin-kegel-test.prg -y <path/to/developer_key.der> -w --unit-test
monkeydo bin/garmin-kegel-test.prg fr57042mm -t
```

`monkeyc` lives in `~/Library/Application Support/Garmin/ConnectIQ/Sdks/<sdk>/bin` (the current SDK path is in `~/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg`) and needs a Java runtime on `PATH` or via `JAVA_HOME`. Any RSA key in PKCS#8 DER form will sign a local build.

`monkey.jungle` sets `project.typecheck = 3` (strict), so no `-l` flag is needed. On SDK 9.2.0 the project builds at strict with **zero warnings** for every product in the manifest, and the test build too. That is the bar: no errors, no new warnings. Build the devices one after another: parallel `monkeyc` runs in the same project directory overwrite each other's generated files and fail with random "Undefined symbol" errors. Every function, parameter and member is annotated.

`.github/workflows/build.yml` compiles with `--unit-test` and runs the tests through `matco/action-connectiq-tester`. It runs on every PR and on pushes to `main`, for `fr57042mm` only, so a break on another product is not caught there.

If `monkeyc` or Java is not available on the machine, you cannot compile. Say so plainly rather than claiming a change builds, and re-read the edit against the type-checker rules below.

`bin/`, `*.prg`, `*.der`, `developer_key*` and `.vscode/` are gitignored. Never commit a developer key.

## Architecture

```
source/KegelApp.mc          AppBase; initial view is MainMenuView; returns the service delegate
source/ReminderService.mc   background ServiceDelegate, fires the reminder prompt
source/model/               no UI imports
  Preset.mc                 PHASE_* enum, Phase, PresetDef, the four hard-coded presets
  WorkoutEngine.mc          phase state machine, wall-clock timing, fires the cues
  Haptics.mc                vibration patterns and their fixed strengths
  HistoryStore.mc           Application.Storage wrapper, key "history"
  RemindersStore.mc         Application.Storage wrapper, key "reminders"
  ReminderScheduler.mc      registers the next reminder as a Background temporal event
  SettingsStore.mc          Application.Storage wrapper, key "saveActivity"
  ActivityLog.mc            records a workout as a Garmin activity (ActivityRecording)
source/views/               one View + Delegate per screen, plus Format.mc (shared text formatting)
source/tests/               (:test) unit tests for Preset, WorkoutEngine, ReminderScheduler, Haptics, TimePicker
resources/strings/          all user-facing strings (Rez.Strings.*)
```

Navigation is a view stack driven by `WatchUi.pushView` / `popView` / `switchToView`:

```
MainMenu ─ Start ────── PresetSelect ─ Workout ─(switchTo)─ WorkoutComplete
         │                             └ Confirmation (stop?)
         ├ History ──── Confirmation (clear?)
         ├ Reminders ─┬ ReminderEdit ─ TimePicker
         │            └ (add) ──────── TimePicker
         ├ Settings
         └ About
```

Every list screen is a `WatchUi.Menu2` subclass paired with a `Menu2InputDelegate`. Custom-drawn screens (Workout, WorkoutComplete, About, TimePicker) extend `WatchUi.View` and size everything from `dc.getWidth()` / `dc.getHeight()` and the font metrics; there are no XML layouts. Pixel constants in `WorkoutView` are for a 390 px screen and go through `scaled()`. Some screens keep the delegate in the same file as the view (About, WorkoutComplete, ReminderEdit, TimePicker, Settings); others use a separate `*Delegate.mc`. Confirmation delegates live in the file of the delegate that pushes them.

### Workout

- A preset is a flat array of `Phase(type, durationSeconds)`. Each squeeze is followed by a relax or a rest, never both: the last hold of a slow set goes straight into the set break (`Preset.appendSlowSet`).
- `WorkoutEngine` derives the phase from active elapsed time (`System.getTimer()`, minus time paused), not from counting ticks. A one-shot timer is re-armed for each whole-second boundary. `advanceTo(sec)` is the clock-free state machine the tests drive; keep it free of timer and clock calls.
- Vibration is the only cue and is fired on entering a phase. The engine never depends on the display. Patterns live in `Haptics.cue()` and are documented at the top of `Haptics.mc` and in the README; keep the two in sync.
- While a squeeze is held, `advanceTo` plays `Haptics.holdPulse()` on each further whole second of the phase (`holdPulseDue`). It is 100 ms at duty 40. 1-second squeezes get no hold pulse. On the FR570 42 mm it is felt and distinct from the phase cues; other watches' motors are unverified.
- Vibration strength is fixed, by the user's decision: phase-change cues at duty 100 (relax 70), hold pulse at 40 (`Haptics.DUTY_*`). A Low / Medium / High setting existed and was removed; do not re-add it unasked. Watches that had it may still hold a `vibe` storage key, which nothing reads.
- `start()` begins or resumes; `pause()` suspends; `abandon()` ends for good. Resuming repeats the current phase's cue.
- `WorkoutView` owns the engine: `onShow` starts/resumes it (unless the user paused with select), `onHide` pauses it. So a hide/show cycle, including the stop prompt, continues from the same second.
- `progressFraction()` is elapsed seconds over `totalDuration()`.
- Only completed workouts are recorded, with the engine's active duration. The completion screen shows the preset name and `HistoryStore.total()`, not the duration. Back asks for confirmation, then abandons silently.
- **Save activity.** With `SettingsStore.saveActivity()` on (off by default, a `ToggleMenuItem` in Settings), `WorkoutView` also drives an `ActivityLog`: it resumes and pauses with the engine (`run()` / `halt()`), saves on completion next to `HistoryStore.record`, and is discarded by `WorkoutView.abandon()`, which the stop prompt calls. Sport `SPORT_GENERIC`, because the owner wants the activity under the watch's "Other" and Generic is the likeliest type for it (not confirmed); the constant is `ActivityLog.SPORT`. The watch adds wrist heart rate and calories to every activity, and the SDK offers no way to leave that out, so do not offer a "time only" option. The `Fit` permission alone moves the app from the watch's app list into its activity list (seen on the FR570 42 mm, accepted by the owner); there is no way to request it only when the setting is on. On the FR570 42 mm the watch also locks the touchscreen while the app runs, as for any activity; every screen must stay usable with buttons alone. The owner confirmed saving works there (2026-12-04); the update path from 1.0.0 is still to be seen (`TODO.md`).

### Storage

| Key | Shape | Notes |
|---|---|---|
| `history` | `[{ "ts" => epochSec, "name" => String, "dur" => seconds }]` | Newest first, capped at 50. `name` is the already-localized preset name, not an id. |
| `total` | `Number` | Workouts completed since the history was last cleared. Not capped, unlike `history`. If missing, `HistoryStore.total()` falls back to the size of `history`. |
| `saveActivity` | `Boolean` | Missing means off. |
| `reminders` | `[{ "h" => 0..23, "m" => 0..59, "on" => Boolean }]` | Insertion order, max 10, times unique. Reminders are addressed by array index everywhere; `RemindersView` sorts by time for display only and keeps the store index as the item id. |

`RemindersStore.all()` drops entries that do not match the shape above and writes the cleaned list back. This self-heals data corrupted by an earlier bug on real devices; keep it. `HistoryStore.all()` skips malformed entries the same way.

Reminder writes are atomic per user action: `TimePickerView` holds the hour and minute in memory, and storage is written once when the minute is confirmed (add or `setTime`). Do not write when the hour is confirmed.

### Reminders

- `RemindersStore.save()` calls `ReminderScheduler.schedule()`, which registers one `Background` temporal event for the soonest enabled reminder (Connect IQ allows only one). `getInitialView` re-registers on every launch.
- When the event fires, `ReminderService.onTemporalEvent` calls `Background.requestApplicationWake` (the system's "open app?" prompt) and registers the next reminder. A background process cannot vibrate or draw, so the prompt is the whole reminder.
- `KegelApp`, `ReminderService`, `RemindersStore` and `ReminderScheduler` are `(:background)`. Anything they call must be too; the strict checker enforces it. The prompt string has `scope="background"` in `strings.xml`.
- On the FR570 42 mm (2026-10-06) a reminder fires at its set time, and the next one fires without the app being opened in between. Not seen: anything on another watch or in the simulator. Only `nextFireTime()` is unit-tested. Do not describe reminders as verified beyond that.

## Release

Distribution is the Connect IQ Store. The listing text, form answers, artwork and screenshots live in `store/`.

- **Never change the application `id` in `manifest.xml`.** The store identifies the app by it and the watch keys `Application.Storage` to it; a new id is a new app with empty history and reminders.
- **Do not sideload a build with the store id onto a watch that has the store version.** On the FR570 42 mm both copies then vanish from the list. Build a throwaway copy outside the repo with another `id` and app name (e.g. "Kegel Dev") and sideload that; it gets its own empty storage.
- **One developer key for the life of the app** (`~/.garmin/developer_key` on the owner's machine). Updates must be signed with the key of the first upload. Never commit it, copy it or generate a replacement.
- **The store package is an `.iq`**, built with `monkeyc -e` (no `-d`) or "Monkey C: Export Project". It contains a build for every product in the manifest, so the store offers the app to all of them: adding a product is a claim that the app works there. A sideload `.prg` is for one device and cannot be uploaded.
- **The version number is not in the repo.** It is entered in the upload form; tag the released commit with it (`v1.0.0`).
- **No medical claims** in the listing or in app strings. The app is an exercise timer.
- **Uploading and submitting are the owner's actions.** They need the owner's Garmin login and are public. Prepare the package and the text, then hand over or ask; do not submit on your own.
- Keep `store/listing.md` in step with the app: device list, presets and durations, reminder limit, permissions.

### Shipping an update

1. `main` holds everything for the release. Strict build with zero warnings for every product (one after another), unit tests green on `fr57042mm`.
2. Bump nothing in the repo; pick the version (semver: new feature = minor) and add a "What's new (version x.y.z)" section to `store/listing.md`, above the older ones. Update the permissions there if the manifest changed.
3. If a screen in the screenshots changed, retake it in the simulator (390 x 390, `fr57042mm`). An agent can only drive the simulator on this machine if Terminal is enabled under Accessibility and under Screen & System Audio Recording. To show a filled history, build a throwaway `.prg` outside the repo with a few lines in `KegelApp.getInitialView` that write entries to `history` and `total`, run it once, then run the normal build; never commit that code.
4. If the icon changed, run `tools/launcher_icon.py` (needs Pillow). The store artwork (hero, cover, device icon) is cut by `tools/store_art.py` from the owner's `art/store_hero.jpg`, so a new launcher icon does not change it; a new store picture means replacing that file and rerunning the script.
5. Export the package with the one developer key: `monkeyc -e -r -f monkey.jungle -o bin/garmin-kegel.iq -y ~/.garmin/developer_key -w` (or "Monkey C: Export Project"). It takes about 20 seconds and reports 65 devices for the 50 products.
6. The owner uploads the `.iq` at https://apps.garmin.com/developer as a new version of the existing app, with the version number, the "What's new" text and any new artwork, and submits it; Garmin reviews it.
7. Once it is live, tag the commit it was built from (`vx.y.z`) and push the tag.

Before installing a store version on a watch that has a sideloaded build with the store id, delete the sideloaded `.prg` from `GARMIN/APPS/` first: on the FR570 42 mm two copies with the same id both vanish from the list.

## Monkey C rules learned the hard way

Each of these cost at least one fix PR (see `git log`).

- **Qualify types.** Files use `using Toybox.Lang;`, so annotations must be `Lang.Number`, `Lang.String`, `Lang.Array`, etc. Bare `Number` does not resolve. The exception is the callback type, which is written bare: `(Method() as Void)?`.
- **Annotate everything.** The build is strict: every parameter, return and member needs a type. `loadResource` results need `as Lang.String`; values read out of a stored `Dictionary` need `as Lang.Number` etc.; arrays passed to `Storage.setValue` need `as Lang.Array<Application.Storage.ValueType>`.
- **Narrow `Storage.getValue`.** It returns a union. Use `instanceof` then `as` before indexing, as in `RemindersStore.all()`.
- **Overrides must match the parent's declared return type exactly**, including nullability (`Object?`, `Drawable?`).
- **Do not use `WatchUi.Picker`.** It was tried twice for time entry. On the FR570 it shows one column at a time, with the title slot near the top and the column slot fixed in the lower half. The system paints after `onUpdate` returns and clips each column's drawable to its slot, so an app cannot move either. It also counts every pattern entry, the ":" separator included, in both `:defaults` and the values passed to `onAccept`; the first attempt stored a Drawable as the minute that way. Time entry is the custom-drawn `TimePickerView`.
- **Refreshing a Menu2:** do it from both `initialize` and `onShow`, and do not call `Menu2.onShow()` as a super-call. Avoid rebuilding when nothing changed, since a rebuild likely resets the scroll position: fixed rows keep their `MenuItem` and call `setSubLabel` (`ReminderEditView.refresh()`); lists compare a signature and use `updateItem` when the row count is unchanged (`RemindersView.rebuild()`). A full rebuild clears with `while (deleteItem(0) != null) {}`. After an in-place change, follow with `WatchUi.requestUpdate()`.
- **`ConfirmationDelegate.onResponse`:** the prompt pops itself. One extra `WatchUi.popView` inside `onResponse` is meant to pop the view under it (the stop-workout flow relies on this; it lands on the preset list on the FR570 42 mm).
- **Menu item ids** are symbols for fixed rows (`:start`, `:add`, `:empty`, `:clear`), integers for indexed rows, and the `PresetDef` object itself in PresetSelect.
- **Guard optional APIs** with `has`, as in `Attention has :vibrate`.
- **The start button is not always select.** On `venu`, `d2air` and `d2airx10` the device profile maps no behavior to it, so `onSelect` only comes from a tap. The custom-drawn screens that act on select also handle `onKey` with `KEY_ENTER` and forward it to `onSelect`.

## Conventions

- Strings go in `resources/strings/strings.xml` and load via `WatchUi.loadResource(Rez.Strings.X)`. Unit suffixes in `Format.mc` (`s`, `m`, `min`) are the exception.
- Clock times and durations are formatted through `Format.mc`, which follows the watch's 12/24-hour setting. The time picker is the exception: fixed 24-hour.
- `TimePickerView` copies the look of the watch's own alarm time screen (title under the menu-title glow, time in the middle, line under the part being set, neighbouring values above and below, green check at the start button). Keep it close to that when changing it.
- Each file opens with a `//`-framed block comment describing the screen or module. Update it when behavior changes.
- 4-space indent, `using` imports, fully typed.
- Stores are `module`s with free functions, not classes.
- Git: one short-lived branch per change named `feat/…`, `fix/…`, `refactor/…`, `docs/…`, `revert/…`, merged to `main` by PR. Conventional Commit subjects, with a body that explains the cause when fixing a bug.
