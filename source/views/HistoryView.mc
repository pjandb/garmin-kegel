using Toybox.WatchUi;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Lang;

//
// Scrollable list of past completed workouts. Each item shows the date as
// the primary label and "<preset> · <duration>" as the sub-label. When
// there are no entries yet, a single placeholder item is shown.
//
class HistoryView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuHistory) });

        var entries = HistoryStore.all();
        if (entries.size() == 0) {
            addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.HistoryEmpty),
                null, :empty, null
            ));
            return;
        }

        for (var i = 0; i < entries.size(); i++) {
            var e = entries[i];
            addItem(new WatchUi.MenuItem(
                formatDate(e["ts"]),
                e["name"] + " · " + formatDuration(e["dur"]),
                :entry, null
            ));
        }
    }

    hidden function formatDate(epochSec) {
        var moment = new Time.Moment(epochSec);
        var info = Gregorian.info(moment, Time.FORMAT_MEDIUM);
        // e.g. "May 29  10:30"
        return Lang.format(
            "$1$ $2$  $3$:$4$",
            [ info.month, info.day.format("%02d"),
              info.hour.format("%02d"), info.min.format("%02d") ]
        );
    }

    hidden function formatDuration(seconds) {
        if (seconds < 60) {
            return seconds.toString() + "s";
        }
        var m = seconds / 60;
        var s = seconds % 60;
        if (s == 0) {
            return m.toString() + "m";
        }
        return m.toString() + "m " + s.toString() + "s";
    }
}
