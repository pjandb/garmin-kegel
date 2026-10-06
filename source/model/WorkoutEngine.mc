using Toybox.Lang;
using Toybox.System;
using Toybox.Timer;
using Toybox.Attention;

//
// Drives a workout: phase state machine, wall-clock timing, vibration dispatch.
//
// Vibration is the only cue (discreet operation). The engine never reads
// from the display — the watch can sleep mid-session and the user still
// gets accurate cues from haptics.
//
// Timing: the current phase is derived from the active time elapsed since
// start (System.getTimer(), minus time spent paused), not from counting
// timer callbacks. A one-shot timer is re-armed for each whole-second
// boundary, so a late callback delays one cue but does not lengthen the
// session. advanceTo() holds the state machine and takes no clock, which is
// what the unit tests drive.
//
// start() begins the workout, or resumes it after pause(). Resuming repeats
// the cue of the phase being resumed into.
//
// Phase transition vibration patterns:
//   SQUEEZE start  : single short pulse
//   RELAX start    : double short pulse
//   REST start     : single long pulse
//   DONE           : triple pulse (long final)
//   READY          : silent (no buzz during pre-countdown)
//
class WorkoutEngine {

    // A callback this close to a second boundary counts as having reached it.
    const TOLERANCE_MS = 100;
    const MIN_TIMER_MS = 50;

    var preset as Preset.PresetDef;
    var phaseIndex as Lang.Number;    // index into preset.phases
    var secondsLeft as Lang.Number;   // seconds remaining in current phase
    var elapsedSec as Lang.Number;    // whole active seconds since start

    hidden var listener as (Method() as Void)?; // called on every state change
    hidden var totalSec as Lang.Number;
    hidden var phaseEndSec as Lang.Number;  // elapsedSec at which the current phase ends
    hidden var bankedMs as Lang.Number;     // active time before the last resume
    hidden var resumedAt as Lang.Number;    // System.getTimer() at the last resume
    hidden var timer as Timer.Timer?;
    hidden var running as Lang.Boolean;
    hidden var finished as Lang.Boolean;
    hidden var abandoned as Lang.Boolean;

    function initialize(presetDef as Preset.PresetDef, changeListener as (Method() as Void)?) {
        preset = presetDef;
        listener = changeListener;
        totalSec = presetDef.totalDuration();
        phaseIndex = 0;
        phaseEndSec = presetDef.phases.size() > 0 ? presetDef.phases[0].duration : 0;
        secondsLeft = phaseEndSec;
        elapsedSec = 0;
        bankedMs = 0;
        resumedAt = 0;
        timer = null;
        running = false;
        finished = false;
        abandoned = false;
    }

    // Begins the workout, or resumes it where pause() left it.
    function start() as Void {
        if (running || finished || abandoned) {
            return;
        }
        running = true;
        resumedAt = System.getTimer();
        var phase = currentPhase();
        if (phase != null) {
            vibrateForPhase(phase.type);
        }
        advanceTo(elapsedSec);
        scheduleTick();
    }

    function pause() as Void {
        if (!running) {
            return;
        }
        bankedMs = activeMs();
        running = false;
        stopTimer();
    }

    // Ends the workout for good; start() does nothing afterwards.
    function abandon() as Void {
        pause();
        abandoned = true;
    }

    function isFinished() as Lang.Boolean {
        return finished;
    }

    function currentPhase() as Preset.Phase? {
        if (phaseIndex < 0 || phaseIndex >= preset.phases.size()) {
            return null;
        }
        return preset.phases[phaseIndex];
    }

    // Elapsed time over total time, 0.0 to 1.0.
    function progressFraction() as Lang.Float {
        if (totalSec <= 0) {
            return 0.0;
        }
        if (elapsedSec >= totalSec) {
            return 1.0;
        }
        return elapsedSec.toFloat() / totalSec.toFloat();
    }

    function onTick() as Void {
        if (!running) {
            return;
        }
        advanceTo((activeMs() + TOLERANCE_MS) / 1000);
        scheduleTick();
    }

    // Moves the state machine to `sec` whole seconds of active time. If
    // several phases were skipped, only the one landed in is cued.
    function advanceTo(sec as Lang.Number) as Void {
        var phases = preset.phases;
        var count = phases.size();
        var entered = false;
        elapsedSec = sec;
        while (phaseIndex < count && sec >= phaseEndSec) {
            phaseIndex += 1;
            if (phaseIndex < count) {
                phaseEndSec += phases[phaseIndex].duration;
                entered = true;
            }
        }
        if (phaseIndex >= count) {
            secondsLeft = 0;
            elapsedSec = totalSec;
            pause();
            finished = true;
            vibrateForPhase(Preset.PHASE_DONE);
            notifyChange();
            return;
        }
        secondsLeft = phaseEndSec - sec;
        if (entered) {
            vibrateForPhase(phases[phaseIndex].type);
        }
        notifyChange();
    }

    hidden function activeMs() as Lang.Number {
        if (!running) {
            return bankedMs;
        }
        return bankedMs + (System.getTimer() - resumedAt);
    }

    hidden function scheduleTick() as Void {
        if (!running) {
            return;
        }
        var delay = (elapsedSec + 1) * 1000 - activeMs();
        if (delay < MIN_TIMER_MS) {
            delay = MIN_TIMER_MS;
        }
        var t = timer;
        if (t == null) {
            t = new Timer.Timer();
            timer = t;
        }
        t.start(method(:onTick), delay, false);
    }

    hidden function stopTimer() as Void {
        var t = timer;
        if (t != null) {
            t.stop();
            timer = null;
        }
    }

    hidden function notifyChange() as Void {
        var l = listener;
        if (l != null) {
            l.invoke();
        }
    }

    hidden function vibrateForPhase(type as Lang.Number) as Void {
        if (!(Attention has :vibrate)) {
            return;
        }
        var pattern;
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
