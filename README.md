# garmin-kegel

A discreet, vibration-only Kegel (pelvic floor) exercise app for Garmin watches, built with Connect IQ (Monkey C).

**MVP target device:** Forerunner 570 (42 mm).

## Features

- 4 presets (Beginner / Intermediate / Advanced / Intense) following the standard PFMT structure (slow endurance + fast power contractions, rest ≥ hold)
- Vibration-only cues with distinct patterns per phase — no tones, screen can sleep mid-session
- Live workout view: large countdown, color-coded phase label, outer progress ring showing elapsed time
- Vibration strength setting (Low / Medium / High) in the main menu
- Pause / resume with the select button; Back asks before stopping
- In-app history of completed sessions (capped at the 50 most recent), with a "Clear history" row
- The completion screen shows how many workouts you have done in total (clearing the history resets the count)
- Up to 10 daily reminders. When one is due and the app is closed, the watch shows its "open app?" prompt

## Preset details

| Preset | Slow phase | Break before fast phase | Fast phase | Duration |
|---|---|---|---|---|
| Beginner | 3s hold / 6s relax × 10 | 15s | 1s / 1s × 10 | 2:02 (~2 min) |
| Intermediate | 6s / 6s × 10, 2 sets with a 30s break between | 30s | 1s / 1s × 10 | 5:11 (~5 min) |
| Advanced | 10s / 10s × 10, 2 sets with a 30s break between | 30s | 1s / 1s × 15 | 7:53 (~8 min) |
| Intense | 10s / 10s × 8 | 10s | 1s / 1s × 10 | 3:03 (~3 min) |

Durations include the 3-second silent countdown at the start. The last hold of a slow set goes straight into the break: there is no relax phase before a break.

## Vibration patterns

- **Squeeze start** — single short pulse
- **Relax start** — double short pulse
- **Set break / transition** — single long pulse
- **Workout complete** — triple pulse
- **Ready countdown** — silent
- **Resume after a pause** — the cue of the phase being resumed is repeated

### Strength

The **Vibration** row in the main menu shows the current strength. Selecting it steps Low → Medium → High → Low and plays a sample squeeze cue at the new strength. Medium is the default. The setting changes how hard the motor is driven, not the patterns:

| Level | Squeeze / break / complete | Relax |
|---|---|---|
| Low | 40% | 30% |
| Medium | 75% | 50% |
| High | 100% | 70% |

The watch's own vibration setting still applies: if vibration is turned off in the system settings, the app stays silent.

---

## Development setup

### 1. Install the Connect IQ SDK

1. Sign in / create a free account at [developer.garmin.com](https://developer.garmin.com/connect-iq/sdk/).
2. Download and run the **Connect IQ SDK Manager** for macOS.
3. Inside the SDK Manager:
   - Install the latest **Connect IQ SDK**.
   - Install the **Forerunner 570** device profile (and any others you want to target).

The SDK Manager places the SDK under `~/Library/Application Support/Garmin/ConnectIQ/Sdks/` and exposes a "current SDK" symlink.

### 2. Install the Monkey C VS Code extension

In VS Code:
1. Open the Extensions panel (`Cmd+Shift+X`).
2. Search for **Monkey C** (publisher: *Garmin*) and install.

### 3. Generate a developer key

Connect IQ requires a private key to sign builds. Easiest path:

- In the Connect IQ SDK Manager: **Tools → Generate Developer Key**, save it as `developer_key.der` somewhere outside the project (e.g. `~/.garmin/developer_key.der`).

Or via OpenSSL:

```bash
openssl genrsa -out ~/.garmin/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER \
  -in ~/.garmin/developer_key.pem \
  -out ~/.garmin/developer_key.der -nocrypt
```

Never commit your key — `*.der` and `developer_key*` are already gitignored.

### 4. Point VS Code at the SDK + key

Open VS Code's settings (`Cmd+,`) and set:

- `monkeyC.developerKeyPath` — full path to your `developer_key.der`
- (The Monkey C extension auto-detects the SDK if the SDK Manager is installed.)

Reload VS Code if it doesn't pick the changes up.

---

## Build & run

### Run in the simulator

1. Open this project folder in VS Code.
2. Press `F5` (or run the command palette: **Monkey C: Run App**).
3. When prompted, choose **fr57042mm** as the target device. It is the only product in the manifest; the 47 mm watch (`fr57047mm`) is not supported yet, see `TODO.md`.

The Connect IQ Simulator launches and loads the app. Vibration is shown as on-screen events in the simulator's status panel.

### Run the unit tests

`source/tests/` holds `(:test)` functions for the presets, the workout engine, the reminder scheduler, the vibration levels and the time picker. Use the Test Explorer in VS Code, or from the command line with the simulator running:

```bash
monkeyc -f monkey.jungle -d fr57042mm -o bin/garmin-kegel-test.prg -y <path/to/developer_key.der> -w --unit-test
monkeydo bin/garmin-kegel-test.prg fr57042mm -t
```

`monkey.jungle` pins strict type checking, so every build is checked at that level.

### Sideload to a Forerunner 570

1. Build a release `.prg`: command palette **Monkey C: Build for Device**.
2. Connect the watch via USB; it mounts as `GARMIN`.
3. Copy the generated `.prg` from `bin/` to `GARMIN/APPS/`.
4. Eject the watch. The app appears in the Connect IQ apps list.

---

## Project structure

```
manifest.xml              # Connect IQ app manifest (FR570 42 mm, Background permission)
monkey.jungle             # Build config (strict type checking)
resources/
  strings/strings.xml
  drawables/
    drawables.xml
    launcher_icon.png     # 54x54 placeholder, swap in a designed icon
source/
  KegelApp.mc             # Application.AppBase entry
  ReminderService.mc      # background service: shows the reminder prompt
  model/
    Preset.mc             # PHASE_* enum, presets, phase builder
    WorkoutEngine.mc      # state machine, wall-clock timing, fires the cues
    Haptics.mc            # vibration patterns and strength setting
    HistoryStore.mc       # Application.Storage wrapper
    RemindersStore.mc     # Application.Storage wrapper
    ReminderScheduler.mc  # registers the next reminder's background event
  views/
    MainMenuView/Delegate     # top-level Menu2
    PresetSelectView/Delegate # preset picker
    WorkoutView/Delegate      # active session UI, pause, stop prompt
    WorkoutCompleteView       # post-session screen
    HistoryView/Delegate      # past sessions list
    RemindersView/Delegate    # reminders list
    ReminderEditView          # time / enabled / delete for one reminder
    TimePickerView            # time entry (24-hour, 5-minute steps), styled after the watch's alarm time screen
    AboutView                 # static info screen
    Format.mc                 # shared time / duration formatting
  tests/                      # (:test) unit tests
```

## Adding more devices

1. In the SDK Manager, install the device profile.
2. Add a `<iq:product id="..."/>` entry to `manifest.xml`.
3. Build & test in the simulator with that device.

The drawing code uses dynamic `dc.getWidth()/getHeight()` so most round screens should work without per-device layouts. Square / rectangular screens may need layout tweaks under `resources-<device>/`.

## Roadmap (post-MVP)

- Custom workout builder (configure hold / rest / reps on watch)
- Localization beyond English
- Optional FIT activity recording so sessions show up in Garmin Connect
- Polished launcher icon
