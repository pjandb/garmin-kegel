using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the vibration strengths. Compiled only with
// `monkeyc --unit-test`; run with `monkeydo <prg> fr57042mm -t`.
//
module HapticsTest {

    // The hold pulse is the weakest, the relax cue sits between it and the
    // strong cues, and every duty cycle is one the motor accepts.
    (:test)
    function dutyOrder(logger as Test.Logger) as Lang.Boolean {
        Test.assert(Haptics.DUTY_HOLD > 0);
        Test.assert(Haptics.DUTY_HOLD < Haptics.DUTY_SOFT);
        Test.assert(Haptics.DUTY_SOFT < Haptics.DUTY_STRONG);
        Test.assert(Haptics.DUTY_STRONG <= 100);
        return true;
    }
}
