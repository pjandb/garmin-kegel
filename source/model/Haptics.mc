using Toybox.Application;
using Toybox.Attention;
using Toybox.Lang;

//
// Vibration cues and the strength setting they are played at.
//
// Patterns, one per phase type:
//   SQUEEZE start  : single short pulse
//   RELAX start    : double short pulse (softer)
//   REST start     : single long pulse
//   DONE           : triple pulse (long final)
//   READY          : silent (no buzz during pre-countdown)
//
// Strength is a level, LEVEL_LOW / LEVEL_MEDIUM / LEVEL_HIGH, stored in
// Application.Storage under "vibe" as 0..2. Anything else in storage reads
// as medium. The level only changes the duty cycle (motor strength) of the
// pulses; their lengths and gaps are the same at every level, so the
// patterns stay recognisable.
//
module Haptics {

    enum {
        LEVEL_LOW    = 0,
        LEVEL_MEDIUM = 1,
        LEVEL_HIGH   = 2
    }

    const KEY = "vibe";
    const LEVEL_COUNT = 3;

    function level() as Lang.Number {
        var v = Application.Storage.getValue(KEY);
        if (v instanceof Lang.Number) {
            var n = v as Lang.Number;
            if (n >= LEVEL_LOW && n <= LEVEL_HIGH) {
                return n;
            }
        }
        return LEVEL_MEDIUM;
    }

    function setLevel(newLevel as Lang.Number) as Void {
        Application.Storage.setValue(KEY, newLevel);
    }

    // The level after `current`, wrapping from high back to low.
    function next(current as Lang.Number) as Lang.Number {
        return (current + 1) % LEVEL_COUNT;
    }

    // Duty cycle, 0..100, for a pulse. `strong` pulses are the squeeze,
    // rest and done cues; the relax cue uses the softer value.
    function duty(strong as Lang.Boolean, atLevel as Lang.Number) as Lang.Number {
        if (atLevel == LEVEL_LOW) {
            return strong ? 40 : 30;
        }
        if (atLevel == LEVEL_HIGH) {
            return strong ? 100 : 70;
        }
        return strong ? 75 : 50;
    }

    // Plays the cue for entering a phase of the given PHASE_* type.
    function cue(type as Lang.Number, atLevel as Lang.Number) as Void {
        if (!(Attention has :vibrate)) {
            return;
        }
        var strong = duty(true, atLevel);
        var soft = duty(false, atLevel);
        var pattern;
        if (type == Preset.PHASE_SQUEEZE) {
            pattern = [ new Attention.VibeProfile(strong, 250) ];
        } else if (type == Preset.PHASE_RELAX) {
            pattern = [
                new Attention.VibeProfile(soft, 120),
                new Attention.VibeProfile(0, 80),
                new Attention.VibeProfile(soft, 120)
            ];
        } else if (type == Preset.PHASE_REST) {
            pattern = [ new Attention.VibeProfile(strong, 600) ];
        } else if (type == Preset.PHASE_DONE) {
            pattern = [
                new Attention.VibeProfile(strong, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(strong, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(strong, 500)
            ];
        } else {
            return; // PHASE_READY: silent
        }
        Attention.vibrate(pattern);
    }
}
