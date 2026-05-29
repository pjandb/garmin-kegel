using Toybox.Lang;
using Toybox.Timer;
using Toybox.Attention;

//
// Drives a workout: phase state machine, 1Hz timer tick, vibration dispatch.
//
// Vibration is the only cue (discreet operation). The engine never reads
// from the display — the watch can sleep mid-session and the user still
// gets accurate cues from haptics.
//
// Phase transition vibration patterns:
//   SQUEEZE start  : single short pulse
//   RELAX start    : double short pulse
//   REST start     : single long pulse
//   DONE           : triple pulse (long final)
//   READY          : silent (no buzz during pre-countdown)
//
class WorkoutEngine {

    var preset;        // Preset.PresetDef
    var listener;      // optional Method to call on every state change
    var phaseIndex;    // index into preset.phases
    var secondsLeft;   // seconds remaining in current phase
    var timer;         // Toybox.Timer.Timer
    var running;       // bool
    var finished;      // bool

    function initialize(presetDef, changeListener) {
        preset = presetDef;
        listener = changeListener;
        phaseIndex = 0;
        secondsLeft = 0;
        running = false;
        finished = false;
    }

    function start() {
        if (running) {
            return;
        }
        running = true;
        finished = false;
        enterPhase(0);
        timer = new Timer.Timer();
        timer.start(method(:onTick), 1000, true);
    }

    function stop() {
        running = false;
        if (timer != null) {
            timer.stop();
            timer = null;
        }
    }

    function abandon() {
        stop();
        notifyChange();
    }

    function isRunning() {
        return running;
    }

    function isFinished() {
        return finished;
    }

    function currentPhase() {
        if (phaseIndex < 0 || phaseIndex >= preset.phases.size()) {
            return null;
        }
        return preset.phases[phaseIndex];
    }

    function progressFraction() {
        var total = preset.phases.size();
        if (total == 0) {
            return 0.0;
        }
        return phaseIndex.toFloat() / total.toFloat();
    }

    function onTick() as Void {
        if (!running) {
            return;
        }
        secondsLeft -= 1;
        if (secondsLeft <= 0) {
            enterPhase(phaseIndex + 1);
        } else {
            notifyChange();
        }
    }

    function enterPhase(idx) {
        phaseIndex = idx;
        if (idx >= preset.phases.size()) {
            secondsLeft = 0;
            finished = true;
            vibrateForPhase(Preset.PHASE_DONE);
            stop();
            notifyChange();
            return;
        }
        var phase = preset.phases[idx];
        secondsLeft = phase.duration;
        vibrateForPhase(phase.type);
        notifyChange();
    }

    function notifyChange() {
        if (listener != null) {
            listener.invoke();
        }
    }

    function vibrateForPhase(type) {
        if (!(Attention has :vibrate)) {
            return;
        }
        var pattern = null;
        if (type == Preset.PHASE_SQUEEZE) {
            pattern = [ new Attention.VibeProfile(75, 250) ];
        } else if (type == Preset.PHASE_RELAX) {
            pattern = [
                new Attention.VibeProfile(50, 120),
                new Attention.VibeProfile(0, 80),
                new Attention.VibeProfile(50, 120)
            ];
        } else if (type == Preset.PHASE_REST) {
            pattern = [ new Attention.VibeProfile(75, 600) ];
        } else if (type == Preset.PHASE_DONE) {
            pattern = [
                new Attention.VibeProfile(75, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(75, 200),
                new Attention.VibeProfile(0, 120),
                new Attention.VibeProfile(75, 500)
            ];
        } else {
            return; // PHASE_READY: silent
        }
        Attention.vibrate(pattern);
    }
}
