# garmin-kegel

A discreet, vibration-only Kegel (pelvic floor) exercise app for Garmin watches, built with Connect IQ (Monkey C).

**MVP target device:** Forerunner 570.

## Features

- 3 evidence-based presets (Beginner / Intermediate / Advanced) following standard PFMT structure (slow endurance + fast power contractions, rest ≥ hold)
- Vibration-only cues with distinct patterns per phase — no tones, screen can sleep mid-session
- Live workout view: large countdown, color-coded phase label, outer progress ring
- In-app history of completed sessions (capped at the 50 most recent)

## Preset details

| Preset | Slow phase | Fast phase | Approx. duration |
|---|---|---|---|
| Beginner | 3s hold / 6s rest × 10 | 1s / 1s × 10 | ~2 min |
| Intermediate | 6s / 6s × 10 (2 sets, 30s break) | 1s / 1s × 10 | ~5 min |
| Advanced | 10s / 10s × 10 (3 sets, 30s break) | 1s / 1s × 15 | ~11 min |

## Vibration patterns

- **Squeeze start** — single short pulse
- **Relax start** — double short pulse
- **Set break / transition** — single long pulse
- **Workout complete** — triple pulse
- **Ready countdown** — silent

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
3. When prompted, choose **fr57042mm** or **fr57047mm** as the target device (matching the size of your watch).

The Connect IQ Simulator launches and loads the app. Vibration is shown as on-screen events in the simulator's status panel.

### Sideload to a Forerunner 570

1. Build a release `.prg`: command palette **Monkey C: Build for Device**.
2. Connect the watch via USB; it mounts as `GARMIN`.
3. Copy the generated `.prg` from `bin/` to `GARMIN/APPS/`.
4. Eject the watch. The app appears in the Connect IQ apps list.

---

## Project structure

```
manifest.xml              # Connect IQ app manifest (FR570)
monkey.jungle             # Build config
resources/
  strings/strings.xml
  drawables/
    drawables.xml
    launcher_icon.png     # placeholder, swap in a designed icon
source/
  KegelApp.mc             # Application.AppBase entry
  model/
    Preset.mc             # PHASE_* enum, presets, phase builder
    WorkoutEngine.mc      # state machine, 1Hz timer, vibration
    HistoryStore.mc       # Application.Storage wrapper
  views/
    MainMenuView/Delegate     # top-level Menu2
    PresetSelectView/Delegate # preset picker
    WorkoutView/Delegate      # active session UI
    WorkoutCompleteView       # post-session screen
    HistoryView/Delegate      # past sessions list
    AboutView                 # static info screen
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
