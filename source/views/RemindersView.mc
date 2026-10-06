using Toybox.Lang;
using Toybox.WatchUi;

//
// Top-level reminders list. Each existing reminder is shown as a Menu2 item
// labeled with its time and on/off state, sorted by time of day. The item
// id is the reminder's index in RemindersStore, not its row. A trailing
// "+ Add reminder" item opens the time pickers; the reminder is created
// once a time has been chosen. The row is left out when the list is full.
//
class RemindersView extends WatchUi.Menu2 {

    hidden var shown as Lang.String = "";    // signature of the list on screen
    hidden var rowCount as Lang.Number = 0;

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuReminders) as Lang.String });
        rebuild();
    }

    // Re-pulls from storage and brings the rows up to date. Called on init
    // and whenever onShow is invoked so edits in sub-views show up when the
    // user returns to this list. Does nothing if storage is unchanged, and
    // replaces rows in place when their number is unchanged, so the scroll
    // position survives everything but an add or delete.
    function rebuild() as Void {
        var list = RemindersStore.all();
        var sig = signature(list);
        if (sig.equals(shown)) {
            return;
        }
        shown = sig;

        var rows = buildRows(list);
        if (rows.size() == rowCount) {
            for (var i = 0; i < rows.size(); i++) {
                updateItem(rows[i], i);
            }
            return;
        }
        while (deleteItem(0) != null) {
            // keep deleting until empty
        }
        for (var i = 0; i < rows.size(); i++) {
            addItem(rows[i]);
        }
        rowCount = rows.size();
    }

    function onShow() as Void {
        rebuild();
    }

    hidden function signature(list as Lang.Array<Lang.Dictionary>) as Lang.String {
        var sig = list.size().toString();
        for (var i = 0; i < list.size(); i++) {
            var r = list[i];
            sig = Lang.format("$1$|$2$:$3$:$4$", [ sig, r["h"], r["m"], r["on"] ]);
        }
        return sig;
    }

    hidden function buildRows(list as Lang.Array<Lang.Dictionary>) as Lang.Array<WatchUi.MenuItem> {
        var rows = [] as Lang.Array<WatchUi.MenuItem>;
        if (list.size() == 0) {
            rows.add(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.ReminderEmpty) as Lang.String,
                null, :empty, null
            ));
        }
        var order = sortedByTime(list);
        for (var i = 0; i < order.size(); i++) {
            var r = list[order[i]];
            rows.add(new WatchUi.MenuItem(
                Format.clock(r["h"] as Lang.Number, r["m"] as Lang.Number),
                WatchUi.loadResource(
                    r["on"] == true ? Rez.Strings.LabelOn : Rez.Strings.LabelOff
                ) as Lang.String,
                order[i],
                null
            ));
        }
        if (list.size() < RemindersStore.MAX_REMINDERS) {
            rows.add(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.ReminderAdd) as Lang.String,
                null, :add, null
            ));
        }
        return rows;
    }

    // Store indices ordered by time of day (insertion sort; the list is tiny).
    hidden function sortedByTime(list as Lang.Array<Lang.Dictionary>) as Lang.Array<Lang.Number> {
        var order = [] as Lang.Array<Lang.Number>;
        for (var i = 0; i < list.size(); i++) {
            var key = minuteOfDay(list[i]);
            var pos = order.size();
            order.add(i);
            while (pos > 0 && minuteOfDay(list[order[pos - 1]]) > key) {
                order[pos] = order[pos - 1];
                pos -= 1;
            }
            order[pos] = i;
        }
        return order;
    }

    hidden function minuteOfDay(r as Lang.Dictionary) as Lang.Number {
        return (r["h"] as Lang.Number) * 60 + (r["m"] as Lang.Number);
    }
}
