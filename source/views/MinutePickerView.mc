using Toybox.Lang;
using Toybox.WatchUi;

//
// Scrollable list of minutes in 5-minute increments (00, 05, ..., 55),
// opened on the given minute. On select, the hour carried over from
// HourPickerView and the chosen minute are written in one go: a new
// reminder is added, or the edited one gets its new time. Then pops back.
// A time that another reminder already has is not saved.
//
class MinutePickerView extends WatchUi.Menu2 {

    function initialize(minute as Lang.Number) {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.ReminderMinute) as Lang.String });
        for (var m = 0; m < 60; m += 5) {
            addItem(new WatchUi.MenuItem(
                m.format("%02d"),
                null, m, null
            ));
        }
        setFocus(minute / 5);
    }
}

class MinutePickerDelegate extends WatchUi.Menu2InputDelegate {

    hidden var index as Lang.Number;
    hidden var hour as Lang.Number;

    function initialize(idx as Lang.Number, chosenHour as Lang.Number) {
        Menu2InputDelegate.initialize();
        index = idx;
        hour = chosenHour;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var minute = item.getId() as Lang.Number;
        if (index == RemindersStore.NEW) {
            RemindersStore.add(hour, minute);
        } else if (!RemindersStore.setTime(index, hour, minute) && (WatchUi has :showToast)) {
            WatchUi.showToast(WatchUi.loadResource(Rez.Strings.ReminderExists) as Lang.String, null);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
