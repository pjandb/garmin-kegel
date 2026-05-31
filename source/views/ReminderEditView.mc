using Toybox.WatchUi;
using Toybox.Lang;

//
// Editor for a single reminder. Three rows: Time, Enabled, Delete.
// Time tap opens TimePickerView; toggle flips enabled in place; delete
// removes the reminder and pops back to RemindersView.
//
// The reminder is identified by its integer index in RemindersStore. The
// editor always reads the latest state from storage when shown so changes
// from the picker views propagate back.
//
class ReminderEditView extends WatchUi.Menu2 {

    var index;

    function initialize(idx) {
        index = idx;
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuReminders) });

        var list = RemindersStore.all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var r = list[index];
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderTime),
            RemindersStore.formatTime(r["h"], r["m"]),
            :time, null
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderEnabled),
            r["on"]
                ? WatchUi.loadResource(Rez.Strings.LabelOn)
                : WatchUi.loadResource(Rez.Strings.LabelOff),
            :toggle, null
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderDelete),
            null, :delete, null
        ));
    }
}

class ReminderEditDelegate extends WatchUi.Menu2InputDelegate {

    var index;

    function initialize(idx) {
        Menu2InputDelegate.initialize();
        index = idx;
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :time) {
            var list = RemindersStore.all();
            if (index < 0 || index >= list.size()) {
                return;
            }
            var r = list[index];
            WatchUi.pushView(
                new TimePickerView(r["h"], r["m"]),
                new TimePickerDelegate(index),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :toggle) {
            var list = RemindersStore.all();
            if (index >= 0 && index < list.size()) {
                var r = list[index];
                RemindersStore.update(index, r["h"], r["m"], !r["on"]);
                // Pop and the user can re-open to see the updated label.
                // (Live in-place label refresh requires Menu2.updateItem
                // wiring — TODO when we revisit refresh behavior.)
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
            }
        } else if (id == :delete) {
            RemindersStore.remove(index);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
