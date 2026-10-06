# garmin-kegel

Vibration-only Kegel (pelvic floor) trainer for Garmin watches. Connect IQ `watch-app` written in Monkey C, ~1.3k lines, no dependencies (no barrels, no permissions).

- Target device: `fr57042mm` only. `fr57047mm` is not a valid product id in the SDK and was removed; do not re-add it.
- `minApiLevel` 3.2.0, English only.
- Known bugs, gaps and unverified device behavior are tracked in `TODO.md`. Check it before starting work, and remove items as they are fixed.
- User setup, sideloading and preset tables live in `README.md`. Parts of it are stale: it still mentions `fr57047mm` and its project tree omits the reminders files.

## Build and verify

There are no tests, no CI and no lint config. The only check is a successful compile plus a manual run in the Connect IQ simulator.

The normal workflow is VS Code with the Garmin Monkey C extension (`F5` / "Monkey C: Run App", "Monkey C: Build for Device"). With the SDK's `bin/` on `PATH`, the CLI equivalent is:

```bash
monkeyc -f monkey.jungle -d fr57042mm -o bin/garmin-kegel.prg -y <path/to/developer_key.der> -w -l 1
monkeydo bin/garmin-kegel.prg fr57042mm   # needs the simulator already running
```

`monkeyc` lives in `~/Library/Application Support/Garmin/ConnectIQ/Sdks/<sdk>/bin` (the current SDK path is in `../current-sdk.cfg`) and needs a Java runtime on `PATH` or via `JAVA_HOME`. Any RSA key in PKCS#8 DER form will sign a local build.

Type-check levels (`-l`): 0 off, 1 gradual, 2 informative, 3 strict. Measured on SDK 9.2.0 at commit `5fc694f`:

| Level | Result |
|---|---|
| 0 | builds, 1 warning (launcher icon is 80x80, device wants 54x54) |
| 1 | builds, 21 warnings (icon + 20 "cannot determine if container access is using container type") |
| 2 | builds, 208 warnings |
| 3 | **fails**, 187 errors, almost all untyped parameters, returns and members |

So the bar is: level 1 must build and should not gain warnings. The code is not strict-clean, despite commit messages that mention the "strict typer". The level is not set in `monkey.jungle`.

If `monkeyc` or Java is not available on the machine, you cannot compile. Say so plainly rather than claiming a change builds, and re-read the edit against the type-checker rules below.

`bin/`, `*.prg`, `*.der`, `developer_key*` and `.vscode/` are gitignored. Never commit a developer key.

## Architecture

```
source/KegelApp.mc          AppBase; initial view is MainMenuView
source/model/               no UI imports
  Preset.mc                 PHASE_* enum, Phase, PresetDef, the three hard-coded presets
  WorkoutEngine.mc          phase state machine, 1 Hz Timer, vibration patterns
  HistoryStore.mc           Application.Storage wrapper, key "history"
  RemindersStore.mc         Application.Storage wrapper, key "reminders"
source/views/               one View + Delegate per screen
resources/strings/          all user-facing strings (Rez.Strings.*)
```

Navigation is a view stack driven by `WatchUi.pushView` / `popView` / `switchToView`:

```
MainMenu ─ Start ────── PresetSelect ─ Workout ─(switchTo)─ WorkoutComplete
         ├ History
         ├ Reminders ── ReminderEdit ─ HourPicker ─(switchTo)─ MinutePicker
         └ About
```

Every list screen is a `WatchUi.Menu2` subclass paired with a `Menu2InputDelegate`. Custom-drawn screens (Workout, WorkoutComplete, About) extend `WatchUi.View` and size everything from `dc.getWidth()` / `dc.getHeight()`; there are no XML layouts. Some screens keep the delegate in the same file as the view (About, WorkoutComplete, ReminderEdit, Hour/MinutePicker); others use a separate `*Delegate.mc`.

### Workout

- A preset is a flat array of `Phase(type, durationSeconds)`. `WorkoutEngine` walks it by index, ticking once per second.
- Vibration is the only cue and is fired from `enterPhase`. The engine never depends on the display. Patterns are documented at the top of `WorkoutEngine.mc` and in the README; keep the two in sync.
- `WorkoutView` owns the engine: `onShow` starts it, `onHide` stops it. `start()` always begins at phase 0, so a hide/show cycle restarts the workout.
- `progressFraction()` is phase index over phase count, not elapsed time.
- Only completed workouts are recorded. Backing out abandons silently.

### Storage

| Key | Shape | Notes |
|---|---|---|
| `history` | `[{ "ts" => epochSec, "name" => String, "dur" => seconds }]` | Newest first, capped at 50. `name` is the already-localized preset name, not an id. |
| `reminders` | `[{ "h" => 0..23, "m" => 0..59, "on" => Boolean }]` | Insertion order. Reminders are addressed by array index everywhere. |

`RemindersStore.all()` drops entries whose `h`/`m` are not Numbers and writes the cleaned list back. This self-heals data corrupted by an earlier bug on real devices; keep it.

### Reminders are storage and UI only

Nothing schedules or fires a reminder. The manifest declares no permissions and there is no background service. Do not describe reminders as working notifications.

## Monkey C rules learned the hard way

Each of these cost at least one fix PR (see `git log`).

- **Qualify types.** Files use `using Toybox.Lang;`, so annotations must be `Lang.Number`, `Lang.String`, `Lang.Array`, etc. Bare `Number` does not resolve.
- **Annotate callbacks.** Any function passed via `method(:name)` (timer ticks, engine listener) or called as a refresh hook needs `as Void`.
- **Narrow `Storage.getValue`.** It returns a union. Use `instanceof` then `as` before indexing, as in `RemindersStore.all()`.
- **Overrides must match the parent's declared return type exactly**, including nullability (`Object?`, `Drawable?`).
- **Do not use `WatchUi.Picker`.** It was tried for time entry and reverted: the minute column rendered wrongly on the FR570, and `onAccept(values)` includes one entry per pattern item (separators too), which led to a Drawable being stored as the minute. Time entry is two Menu2 lists (hour, then minute in 5-minute steps).
- **Refreshing a Menu2:** clear with `while (deleteItem(0) != null) {}`, re-add items in a `rebuild()` method, and call it from both `initialize` and `onShow`. Do not call `Menu2.onShow()` as a super-call. After an in-place change, call `rebuild()` then `WatchUi.requestUpdate()`.
- **Menu item ids** are symbols for fixed rows (`:start`, `:add`, `:empty`), integers for indexed rows, and the `PresetDef` object itself in PresetSelect.
- **Guard optional APIs** with `has`, as in `Attention has :vibrate`.

## Conventions

- Strings go in `resources/strings/strings.xml` and load via `WatchUi.loadResource(Rez.Strings.X)`. (The About tagline is still hard-coded.)
- Each file opens with a `//`-framed block comment describing the screen or module. Update it when behavior changes; a few are currently out of date (`MainMenuView`, `WorkoutCompleteView`, `ReminderEditView`).
- 4-space indent, `using` imports, mostly untyped code with annotations added only where the type checker demands them.
- Stores are `module`s with free functions, not classes.
- Git: one short-lived branch per change named `feat/…`, `fix/…`, `refactor/…`, `docs/…`, `revert/…`, merged to `main` by PR. Conventional Commit subjects, with a body that explains the cause when fixing a bug.
