using Toybox.Attention;
using Toybox.Lang;

//
// Vibration cues.
//
// Patterns, one per phase type:
//   SQUEEZE start  : single short pulse
//   SQUEEZE hold   : one very short, weak pulse on each further second of
//                    the squeeze
//   RELAX start    : double short pulse (softer)
//   REST start     : single long pulse
//   DONE           : triple pulse (long final)
//   READY          : silent (no buzz during pre-countdown)
//
// Strength is fixed; there is no setting. The cues that mark a phase change
// drive the motor at full strength (the relax cue a step below), and the
// hold pulse stays well under them: it is the background beat of a squeeze.
//
module Haptics {

    // Duty cycles, 0..100.
    const DUTY_STRONG = 100;  // squeeze, rest and done cues
    const DUTY_SOFT = 70;     // relax cue
    const DUTY_HOLD = 40;     // hold pulse

    const HOLD_PULSE_MS = 100;

    // Plays one hold pulse, the beat felt while a squeeze is being held.
    function holdPulse() as Void {
        if (!(Attention has :vibrate)) {
            return;
        }
        Attention.vibrate([ new Attention.VibeProfile(DUTY_HOLD, HOLD_PULSE_MS) ]);
    }

    // Plays the cue for entering a phase of the given PHASE_* type.
    function cue(type as Lang.Number) as Void {
        if (!(Attention has :vibrate)) {
            return;
        }
        var pattern;
        if (type == Preset.PHASE_SQUEEZE) {
            pattern = [ new Attention.VibeProfile(DUTY_STRONG, 250) ];
        } else if (type == Preset.PHASE_RELAX) {
            pattern = [
                new Attention.VibeProfile(DUTY_SOFT, 120),
                new Attention.VibeProfile(0, 80),
                new Attention.VibeProfile(DUTY_SOFT, 120)
            ];
        } else if (type == Preset.PHASE_REST) {
            pattern = [ new Attention.VibeProfile(DUTY_STRONG, 600) ];
        } else if (type == Preset.PHASE_DONE) {
            pattern = [
                new Attention.VibeProfile(DUTY_STRONG, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(DUTY_STRONG, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(DUTY_STRONG, 500)
            ];
        } else {
            return; // PHASE_READY: silent
        }
        Attention.vibrate(pattern);
    }
}
