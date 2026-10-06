using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the preset definitions. Compiled only with
// `monkeyc --unit-test`; run with `monkeydo <prg> fr57042mm -t`.
//
module PresetTest {

    (:test)
    function totalDurations(logger as Test.Logger) as Lang.Boolean {
        Test.assertEqual(Preset.beginner().totalDuration(), 122);
        Test.assertEqual(Preset.intermediate().totalDuration(), 311);
        Test.assertEqual(Preset.advanced().totalDuration(), 473);
        Test.assertEqual(Preset.intense().totalDuration(), 183);
        return true;
    }

    // Every preset opens with the silent countdown, then follows each
    // squeeze with either a relax or a rest, never both.
    (:test)
    function phaseOrder(logger as Test.Logger) as Lang.Boolean {
        var presets = Preset.all();
        for (var p = 0; p < presets.size(); p++) {
            var phases = presets[p].phases;
            Test.assertEqual(phases[0].type, Preset.PHASE_READY);
            Test.assertEqual(phases[phases.size() - 1].type, Preset.PHASE_RELAX);
            for (var i = 1; i < phases.size(); i++) {
                var type = phases[i].type;
                var prev = phases[i - 1].type;
                Test.assert(phases[i].duration > 0);
                if (type == Preset.PHASE_SQUEEZE) {
                    Test.assert(prev != Preset.PHASE_SQUEEZE);
                } else if (type == Preset.PHASE_RELAX) {
                    Test.assertEqual(prev, Preset.PHASE_SQUEEZE);
                } else {
                    Test.assertEqual(type, Preset.PHASE_REST);
                    Test.assertEqual(prev, Preset.PHASE_SQUEEZE);
                }
            }
        }
        return true;
    }

    // Rest >= hold: each relax or rest lasts at least as long as the
    // squeeze before it.
    (:test)
    function restAtLeastHold(logger as Test.Logger) as Lang.Boolean {
        var presets = Preset.all();
        for (var p = 0; p < presets.size(); p++) {
            var phases = presets[p].phases;
            for (var i = 1; i < phases.size(); i++) {
                if (phases[i].type == Preset.PHASE_RELAX || phases[i].type == Preset.PHASE_REST) {
                    Test.assert(phases[i].duration >= phases[i - 1].duration);
                }
            }
        }
        return true;
    }
}
