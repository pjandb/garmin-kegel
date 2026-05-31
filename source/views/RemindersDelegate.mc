using Toybox.WatchUi;
using Toybox.Lang;

class RemindersDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :add) {
            // Default new reminder at 09:00, enabled, then open editor for it.
            RemindersStore.add(9, 0);
            var newIndex = RemindersStore.all().size() - 1;
            pushEditor(newIndex);
        } else if (id == :empty) {
            // No-op
        } else {
            // id is the integer index of the reminder
            pushEditor(id);
        }
    }

    hidden function pushEditor(idx) {
        var v = new ReminderEditView(idx);
        WatchUi.pushView(
            v,
            new ReminderEditDelegate(idx, v),
            WatchUi.SLIDE_LEFT
        );
    }
}
