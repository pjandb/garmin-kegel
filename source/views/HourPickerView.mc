using Toybox.WatchUi;
using Toybox.Lang;

//
// Scrollable list of hours 00..23. On select, updates the reminder's hour
// in storage and switches to MinutePickerView. Back returns to the editor.
//
class HourPickerView extends WatchUi.Menu2 {

    var index;

    function initialize(idx) {
        index = idx;
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.ReminderHour) });
        for (var h = 0; h < 24; h++) {
            addItem(new WatchUi.MenuItem(
                h.format("%02d"),
                null, h, null
            ));
        }
    }
}

class HourPickerDelegate extends WatchUi.Menu2InputDelegate {

    var index;

    function initialize(idx) {
        Menu2InputDelegate.initialize();
        index = idx;
    }

    function onSelect(item) {
        var hour = item.getId();
        var list = RemindersStore.all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var r = list[index];
        RemindersStore.update(index, hour, r["m"], r["on"]);
        WatchUi.switchToView(
            new MinutePickerView(index),
            new MinutePickerDelegate(index),
            WatchUi.SLIDE_LEFT
        );
    }
}
