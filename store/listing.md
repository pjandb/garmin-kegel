# Connect IQ Store listing

Text for the store upload form. Screenshots go next to this file in `store/screenshots/`.

Version 1.0.0 is live with this text. How to ship an update is in `CLAUDE.md` ("Release").

## Title

Kegel

## Category

Health & Fitness

## Description

Kegel is a discreet pelvic floor exercise timer for your wrist. Pick a workout, lower your arm, and let the vibration tell you when to squeeze and when to relax. No sound, no need to look at the screen.

HOW IT WORKS
Every phase has its own vibration, so you can follow a whole session by feel:
- Squeeze: one short pulse, then a soft pulse each second while you hold
- Relax: two short pulses
- Break between sets: one long pulse
- Finished: three pulses

If you do look, the screen shows the current phase, a large countdown and a ring that fills as the session progresses.

FOUR WORKOUTS
Each one combines slow holds for endurance with quick squeezes for strength.
- Beginner: 3 s holds, about 2 minutes
- Intermediate: 6 s holds, two sets, about 5 minutes
- Advanced: 10 s holds, two sets, about 8 minutes
- Intense: 10 s holds with a short break, about 3 minutes

ALSO INCLUDED
- Pause and resume with the start button; back asks before stopping
- History of your completed sessions and a running total
- Up to 10 daily reminders. When one is due, the watch asks whether to open the app
- Optional: save completed workouts to your Garmin activity history (Settings, off by default)

PRIVATE BY DESIGN
Everything stays on the watch. No account, no phone app, no internet connection. Nothing is written to Garmin Connect unless you turn on "Save activity" in the app's settings; then each completed workout is saved as an activity on the watch and syncs to Garmin Connect like any other, with the heart rate and calories the watch records during it.

GOOD TO KNOW
- Vibration must be enabled in the watch's system settings.
- Developed and tested on the Forerunner 570. Also offered for other round AMOLED Garmin watches (Forerunner, fēnix, epix, Venu, vívoactive, Instinct 3 AMOLED); see the compatible devices list.
- English only.

This app is an exercise timer, not a medical device, and it does not give medical advice. If you have pain or a pelvic health condition, talk to a doctor or pelvic floor physiotherapist before starting.

## What's new (version 1.1.0)

- New app icon.
- New Settings menu with "Save activity": completed workouts can be saved to your Garmin activity history. Off by default.
- The app now asks for permission to record activities. It is used only when "Save activity" is on.
- Because it can record activities, the watch now lists Kegel with your activities (start button) instead of with the apps. As during other activities, the watch may lock the touchscreen while Kegel is open; all screens work with the buttons, or turn on touch for activities in the watch's system settings.

## What's new (version 1.0.0)

First release.

## Permissions, as the store will show them

- Run in the background: used only to show the reminder prompt at the times you set.
- Record activities (FIT): used only when "Save activity" is on, to save completed workouts to the activity history. [Check the exact wording the store shows for the `Fit` permission.]

## Other answers the upload form asks for

- Category: Health & Fitness.
- Data: everything stays in `Application.Storage` on the watch. No network, no phone app. With "Save activity" on (off by default), each completed workout is saved as a watch activity, which the watch syncs to Garmin Connect with the heart rate and calories it recorded. If a privacy policy is asked for, that is its whole content.
- Languages: English only.
- Price: free; there is no payment code.
- Artwork, at the sizes the form gave on 2026-10-07, cut by `tools/store_art.py` from the owner's artwork `art/store_hero.jpg` (figure on a stool in a glowing ring with vibration arcs): `hero.png` (1440 x 720, optional, limit 2048 KB) is the whole picture; `cover.png` (500 x 500, required, limit 300 KB) and `device-icon-128.png` (128 x 128, optional, full colour) are the ring alone. The form also wants the device icon in reduced-colour variants "as labeled"; those labels were not recorded and the variants are not drawn.
- Screenshots: `store/screenshots/`, 390 x 390 simulator captures of the FR570 42 mm, uploaded in file-name order.
