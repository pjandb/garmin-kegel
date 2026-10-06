using Toybox.Background;
using Toybox.Lang;
using Toybox.Time;

//
// Registers the background event for the next enabled reminder.
//
// Connect IQ holds a single temporal event per app, so only the soonest
// reminder is ever registered. schedule() runs after every change to the
// reminder list, on app start, and from ReminderService after an event
// fires, which chains one reminder to the next.
//
// Temporal events cannot run less than 5 minutes after the previous one.
// Reminder minutes are in 5-minute steps and times are unique, so this
// only bites when an event ran late; the next one is then pushed back to
// the 5-minute mark instead of being rejected.
//
// Times are local midnight plus h:m, so on a daylight-saving change day a
// reminder fires an hour off once.
//
(:background)
module ReminderScheduler {

    const DAY_SEC = 86400;
    const MIN_GAP_SEC = 300;
    // A reminder due within this many seconds counts as already fired, so
    // the service does not re-register the one it is handling.
    const FIRED_MARGIN_SEC = 60;

    // Epoch seconds of the soonest enabled reminder after nowSec, or null
    // if none is enabled. todaySec is local midnight today.
    function nextFireTime(list as Lang.Array<Lang.Dictionary>, nowSec as Lang.Number, todaySec as Lang.Number) as Lang.Number? {
        var best = null;
        for (var i = 0; i < list.size(); i++) {
            var r = list[i];
            if (r["on"] != true) {
                continue;
            }
            var t = todaySec + (r["h"] as Lang.Number) * 3600 + (r["m"] as Lang.Number) * 60;
            if (t <= nowSec + FIRED_MARGIN_SEC) {
                t += DAY_SEC;
            }
            if (best == null || t < best) {
                best = t;
            }
        }
        return best;
    }

    function schedule(list as Lang.Array<Lang.Dictionary>) as Void {
        if (!(Toybox has :Background)) {
            return;
        }
        var next = nextFireTime(list, Time.now().value(), Time.today().value());
        if (next == null) {
            Background.deleteTemporalEvent();
            return;
        }
        var last = Background.getLastTemporalEventTime();
        if (last != null && next < last.value() + MIN_GAP_SEC) {
            next = last.value() + MIN_GAP_SEC;
        }
        Background.registerForTemporalEvent(new Time.Moment(next));
    }

    function reschedule() as Void {
        schedule(RemindersStore.all());
    }
}
