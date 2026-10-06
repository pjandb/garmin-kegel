using Toybox.Lang;
using Toybox.Test;

//
// Unit tests for picking the next reminder. nextFireTime() is pure: "now"
// and local midnight are passed in.
//
module ReminderSchedulerTest {

    const MIDNIGHT = 1000000;

    function reminder(h as Lang.Number, m as Lang.Number, on as Lang.Boolean) as Lang.Dictionary {
        return { "h" => h, "m" => m, "on" => on };
    }

    (:test)
    function nothingEnabledGivesNull(logger as Test.Logger) as Lang.Boolean {
        Test.assert(ReminderScheduler.nextFireTime([] as Lang.Array<Lang.Dictionary>, MIDNIGHT, MIDNIGHT) == null);
        Test.assert(ReminderScheduler.nextFireTime([ reminder(9, 0, false) ] as Lang.Array<Lang.Dictionary>, MIDNIGHT, MIDNIGHT) == null);
        return true;
    }

    (:test)
    function picksSoonestEnabled(logger as Test.Logger) as Lang.Boolean {
        var list = [ reminder(21, 30, true), reminder(7, 0, false), reminder(9, 5, true) ] as Lang.Array<Lang.Dictionary>;
        var now = MIDNIGHT + 8 * 3600;
        Test.assert(ReminderScheduler.nextFireTime(list, now, MIDNIGHT) == MIDNIGHT + 9 * 3600 + 5 * 60);
        return true;
    }

    (:test)
    function passedTimesRollToTomorrow(logger as Test.Logger) as Lang.Boolean {
        var list = [ reminder(9, 0, true), reminder(21, 30, true) ] as Lang.Array<Lang.Dictionary>;
        var now = MIDNIGHT + 22 * 3600;
        Test.assert(ReminderScheduler.nextFireTime(list, now, MIDNIGHT) == MIDNIGHT + ReminderScheduler.DAY_SEC + 9 * 3600);
        return true;
    }

    // The service runs at, or a moment before, the time it is handling and
    // must not register that same reminder again.
    (:test)
    function reminderBeingHandledIsSkipped(logger as Test.Logger) as Lang.Boolean {
        var list = [ reminder(9, 0, true), reminder(9, 5, true) ] as Lang.Array<Lang.Dictionary>;
        var nine = MIDNIGHT + 9 * 3600;
        Test.assert(ReminderScheduler.nextFireTime(list, nine - 2, MIDNIGHT) == nine + 300);
        Test.assert(ReminderScheduler.nextFireTime(list, nine + 2, MIDNIGHT) == nine + 300);
        return true;
    }
}
