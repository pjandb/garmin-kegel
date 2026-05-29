using Toybox.WatchUi;
using Toybox.Lang;

//
// Scrollable list of minutes in 5-minute increments (00, 05, ..., 55).
// On select, updates the reminder's minute and pops back to the editor.
//
class MinutePickerView extends WatchUi.Menu2 {

    var index;

    function initialize(idx) {
        index = idx;
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.ReminderMinute) });
        for (var m = 0; m < 60; m += 5) {
            addItem(new WatchUi.MenuItem(
                m.format("%02d"),
                null, m, null
            ));
        }
    }
}

class MinutePickerDelegate extends WatchUi.Menu2InputDelegate {

    var index;

    function initialize(idx) {
        Menu2InputDelegate.initialize();
        index = idx;
    }

    function onSelect(item) {
        var minute = item.getId();
        var list = RemindersStore.all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var r = list[index];
        RemindersStore.update(index, r["h"], minute, r["on"]);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
