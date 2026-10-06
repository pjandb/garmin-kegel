using Toybox.Lang;
using Toybox.WatchUi;

class RemindersDelegate extends WatchUi.Menu2InputDelegate {

    // A new reminder's picker opens at 12:00.
    const DEFAULT_HOUR = 12;
    const DEFAULT_MINUTE = 0;

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :add) {
            var picker = new TimePickerView(DEFAULT_HOUR, DEFAULT_MINUTE);
            WatchUi.pushView(
                picker,
                new TimePickerDelegate(RemindersStore.NEW, picker),
                WatchUi.SLIDE_LEFT
            );
        } else if (id instanceof Lang.Number) {
            // id is the reminder's index in RemindersStore
            var v = new ReminderEditView(id);
            WatchUi.pushView(
                v,
                new ReminderEditDelegate(id, v),
                WatchUi.SLIDE_LEFT
            );
        }
    }
}
