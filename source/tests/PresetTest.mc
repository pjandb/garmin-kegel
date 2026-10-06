using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the preset definitions. Compiled only with
// `monkeyc --unit-test`; run with `monkeydo <prg> fr57042mm -t`.
//
module PresetTest {

    (:test)
    function totalDurations(logger as Test.Logger) as Lang.Boolean {
        Test.assertEqual(Preset.beginner().totalDuration(), 128);
        Test.assertEqual(Preset.intermediate().totalDuration(), 323);
        Test.assertEqual(Preset.advanced().totalDuration(), 723);
        return true;
    }

    // Every preset opens with the silent countdown, then alternates
    // squeeze and relax, with rests only directly after a relax.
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
                    Test.assertEqual(prev, Preset.PHASE_RELAX);
                }
            }
        }
        return true;
    }

    // Rest >= hold: each relax lasts at least as long as its squeeze.
    (:test)
    function restAtLeastHold(logger as Test.Logger) as Lang.Boolean {
        var presets = Preset.all();
        for (var p = 0; p < presets.size(); p++) {
            var phases = presets[p].phases;
            for (var i = 1; i < phases.size(); i++) {
                if (phases[i].type == Preset.PHASE_RELAX) {
                    Test.assert(phases[i].duration >= phases[i - 1].duration);
                }
            }
        }
        return true;
    }
}
