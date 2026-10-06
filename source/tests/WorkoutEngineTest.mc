using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the engine's state machine. They drive advanceTo()
// directly, so no timer runs and no clock is read.
//
module WorkoutEngineTest {

    function tiny() as Preset.PresetDef {
        return new Preset.PresetDef(Rez.Strings.PresetBeginner, [
            new Preset.Phase(Preset.PHASE_READY, 3),
            new Preset.Phase(Preset.PHASE_SQUEEZE, 2),
            new Preset.Phase(Preset.PHASE_RELAX, 4)
        ] as Lang.Array<Preset.Phase>);
    }

    // DONE is reached after exactly totalDuration() seconds, not before.
    (:test)
    function finishesAtTotalDuration(logger as Test.Logger) as Lang.Boolean {
        var presets = Preset.all();
        for (var p = 0; p < presets.size(); p++) {
            var engine = new WorkoutEngine(presets[p], null);
            var total = presets[p].totalDuration();
            for (var s = 1; s < total; s++) {
                engine.advanceTo(s);
                Test.assert(!engine.isFinished());
            }
            engine.advanceTo(total);
            Test.assert(engine.isFinished());
            Test.assertEqual(engine.elapsedSec, total);
            Test.assertEqual(engine.secondsLeft, 0);
        }
        return true;
    }

    (:test)
    function countsDownWithinPhases(logger as Test.Logger) as Lang.Boolean {
        var engine = new WorkoutEngine(tiny(), null);
        Test.assertEqual(engine.phaseIndex, 0);
        Test.assertEqual(engine.secondsLeft, 3);
        engine.advanceTo(2);
        Test.assertEqual(engine.phaseIndex, 0);
        Test.assertEqual(engine.secondsLeft, 1);
        engine.advanceTo(3);
        Test.assertEqual(engine.phaseIndex, 1);
        Test.assertEqual(engine.secondsLeft, 2);
        engine.advanceTo(5);
        Test.assertEqual(engine.phaseIndex, 2);
        Test.assertEqual(engine.secondsLeft, 4);
        return true;
    }

    // A late callback lands in the right phase instead of stretching the session.
    (:test)
    function skipsPhasesAfterLateTick(logger as Test.Logger) as Lang.Boolean {
        var engine = new WorkoutEngine(tiny(), null);
        engine.advanceTo(7);
        Test.assertEqual(engine.phaseIndex, 2);
        Test.assertEqual(engine.secondsLeft, 2);
        engine.advanceTo(60);
        Test.assert(engine.isFinished());
        Test.assertEqual(engine.elapsedSec, 9);
        return true;
    }

    // Progress follows elapsed time, not the number of phases passed.
    (:test)
    function progressTracksTime(logger as Test.Logger) as Lang.Boolean {
        var engine = new WorkoutEngine(tiny(), null);
        Test.assertEqual(engine.progressFraction(), 0.0);
        engine.advanceTo(3);
        Test.assertEqual(engine.progressFraction(), 3.0 / 9.0);
        engine.advanceTo(9);
        Test.assertEqual(engine.progressFraction(), 1.0);
        return true;
    }

    // Hold pulses fall on the seconds inside a squeeze, once per second, and
    // not in the other phases. The entry second is cued instead (advanceTo
    // does not ask for a pulse when it has entered a phase).
    (:test)
    function holdPulseOnlyInsideSqueeze(logger as Test.Logger) as Lang.Boolean {
        var engine = new WorkoutEngine(tiny(), null);
        engine.advanceTo(1);
        Test.assert(!engine.holdPulseDue(0));   // ready
        engine.advanceTo(3);
        engine.advanceTo(4);
        Test.assert(engine.holdPulseDue(3));    // second second of the squeeze
        Test.assert(!engine.holdPulseDue(4));   // same second again
        engine.advanceTo(5);
        engine.advanceTo(6);
        Test.assert(!engine.holdPulseDue(5));   // relax
        return true;
    }

    (:test)
    function emptyPresetFinishesAtOnce(logger as Test.Logger) as Lang.Boolean {
        var engine = new WorkoutEngine(
            new Preset.PresetDef(Rez.Strings.PresetBeginner, [] as Lang.Array<Preset.Phase>), null);
        engine.advanceTo(0);
        Test.assert(engine.isFinished());
        Test.assertEqual(engine.progressFraction(), 0.0);
        return true;
    }
}
