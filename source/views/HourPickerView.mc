using Toybox.Lang;
using Toybox.WatchUi;

//
// Scrollable list of hours 00..23, opened on the given hour. On select,
// switches to MinutePickerView and hands it the chosen hour; nothing is
// written to storage until a minute is picked. Back discards the change.
//
class HourPickerView extends WatchUi.Menu2 {

    function initialize(hour as Lang.Number) {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.ReminderHour) as Lang.String });
        for (var h = 0; h < 24; h++) {
            addItem(new WatchUi.MenuItem(
                Format.hourLabel(h),
                null, h, null
            ));
        }
        setFocus(hour);
    }
}

class HourPickerDelegate extends WatchUi.Menu2InputDelegate {

    hidden var index as Lang.Number;  // reminder being edited, or RemindersStore.NEW
    hidden var minute as Lang.Number; // minute to open the next list on

    function initialize(idx as Lang.Number, currentMinute as Lang.Number) {
        Menu2InputDelegate.initialize();
        index = idx;
        minute = currentMinute;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var hour = item.getId() as Lang.Number;
        WatchUi.switchToView(
            new MinutePickerView(minute),
            new MinutePickerDelegate(index, hour),
            WatchUi.SLIDE_LEFT
        );
    }
}
