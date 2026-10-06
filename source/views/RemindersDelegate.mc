using Toybox.Lang;
using Toybox.WatchUi;

class RemindersDelegate extends WatchUi.Menu2InputDelegate {

    // A new reminder's pickers open at 09:00.
    const DEFAULT_HOUR = 9;
    const DEFAULT_MINUTE = 0;

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :add) {
            WatchUi.pushView(
                new HourPickerView(DEFAULT_HOUR),
                new HourPickerDelegate(RemindersStore.NEW, DEFAULT_MINUTE),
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
