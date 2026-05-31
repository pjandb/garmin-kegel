using Toybox.WatchUi;
using Toybox.Lang;

//
// Top-level reminders list. Each existing reminder is shown as a Menu2 item
// labeled with its time and on/off state. A trailing "+ Add reminder" item
// inserts a new entry (default 09:00, enabled) and immediately opens it for
// editing.
//
class RemindersView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuReminders) });

        var list = RemindersStore.all();
        if (list.size() == 0) {
            addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.ReminderEmpty),
                null, :empty, null
            ));
        } else {
            for (var i = 0; i < list.size(); i++) {
                var r = list[i];
                addItem(new WatchUi.MenuItem(
                    RemindersStore.formatTime(r["h"], r["m"]),
                    r["on"]
                        ? WatchUi.loadResource(Rez.Strings.LabelOn)
                        : WatchUi.loadResource(Rez.Strings.LabelOff),
                    i,
                    null
                ));
            }
        }

        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderAdd),
            null, :add, null
        ));
    }
    // TODO: refresh after returning from the editor (changes are persisted
    // but the list shows stale labels until the user navigates back to the
    // main menu and re-enters Reminders).
}
