using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for the time picker's stepping. Compiled only with
// `monkeyc --unit-test`; run with `monkeydo <prg> fr57042mm -t`. What the
// picker draws and how it reacts to input are not covered.
//
module TimePickerTest {

    // Hours and minutes wrap around at both ends.
    (:test)
    function wrapsAtBothEnds(logger as Test.Logger) as Lang.Boolean {
        Test.assertEqual(TimePickerView.wrap(14, 1, 24), 15);
        Test.assertEqual(TimePickerView.wrap(14, -1, 24), 13);
        Test.assertEqual(TimePickerView.wrap(23, 1, 24), 0);
        Test.assertEqual(TimePickerView.wrap(0, -1, 24), 23);
        Test.assertEqual(TimePickerView.wrap(55, TimePickerView.MINUTE_STEP, 60), 0);
        Test.assertEqual(TimePickerView.wrap(0, -TimePickerView.MINUTE_STEP, 60), 55);
        return true;
    }

    // Stepping moves only the part being set, and a start minute off the
    // step grid is rounded down onto it.
    (:test)
    function stepsTheActiveField(logger as Test.Logger) as Lang.Boolean {
        var view = new TimePickerView(23, 58);
        Test.assertEqual(view.getMinute(), 55);
        view.step(1);
        Test.assertEqual(view.getHour(), 0);
        Test.assertEqual(view.getMinute(), 55);

        view.setField(TimePickerView.FIELD_MINUTE);
        view.step(1);
        Test.assertEqual(view.getHour(), 0);
        Test.assertEqual(view.getMinute(), 0);
        view.step(-1);
        Test.assertEqual(view.getMinute(), 55);
        return true;
    }
}
