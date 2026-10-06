using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the vibration strength levels. Compiled only with
// `monkeyc --unit-test`; run with `monkeydo <prg> fr57042mm -t`.
//
module HapticsTest {

    // Each level is stronger than the one below it, for both pulse kinds,
    // and every duty cycle is one the motor accepts.
    (:test)
    function dutyRisesWithLevel(logger as Test.Logger) as Lang.Boolean {
        var kinds = [ true, false ] as Lang.Array<Lang.Boolean>;
        for (var k = 0; k < kinds.size(); k++) {
            var low = Haptics.duty(kinds[k], Haptics.LEVEL_LOW);
            var medium = Haptics.duty(kinds[k], Haptics.LEVEL_MEDIUM);
            var high = Haptics.duty(kinds[k], Haptics.LEVEL_HIGH);
            Test.assert(low > 0);
            Test.assert(low < medium);
            Test.assert(medium < high);
            Test.assert(high <= 100);
        }
        return true;
    }

    // The relax cue stays softer than the others at every level.
    (:test)
    function softBelowStrong(logger as Test.Logger) as Lang.Boolean {
        for (var level = 0; level < Haptics.LEVEL_COUNT; level++) {
            Test.assert(Haptics.duty(false, level) < Haptics.duty(true, level));
        }
        return true;
    }

    (:test)
    function nextCyclesThroughLevels(logger as Test.Logger) as Lang.Boolean {
        Test.assertEqual(Haptics.next(Haptics.LEVEL_LOW), Haptics.LEVEL_MEDIUM);
        Test.assertEqual(Haptics.next(Haptics.LEVEL_MEDIUM), Haptics.LEVEL_HIGH);
        Test.assertEqual(Haptics.next(Haptics.LEVEL_HIGH), Haptics.LEVEL_LOW);
        return true;
    }
}
