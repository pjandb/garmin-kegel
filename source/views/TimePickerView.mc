using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Lang;

//
// Two-column WatchUi.Picker for selecting a reminder's time.
//
// Hour column: 00..23
// Minute column: 00, 05, 10, ..., 55 (5-minute steps)
//
// On accept, writes both values back to the reminder via RemindersStore
// and pops back to the editor.
//
class TimePickerView extends WatchUi.Picker {

    function initialize(defaultHour, defaultMinute) {
        var title = new WatchUi.Text({
            :text => WatchUi.loadResource(Rez.Strings.ReminderTime),
            :color => Graphics.COLOR_WHITE,
            :font => Graphics.FONT_SMALL,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => WatchUi.LAYOUT_VALIGN_TOP
        });
        var separator = new WatchUi.Text({
            :text => ":",
            :color => Graphics.COLOR_WHITE,
            :font => Graphics.FONT_NUMBER_MEDIUM,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => WatchUi.LAYOUT_VALIGN_CENTER
        });
        var hourFactory = new NumberFactory(0, 23, 1, "%02d");
        var minuteFactory = new NumberFactory(0, 55, 5, "%02d");

        Picker.initialize({
            :title => title,
            :pattern => [ hourFactory, separator, minuteFactory ],
            :defaults => [ defaultHour, defaultMinute / 5 ]
        });
    }
}

class TimePickerDelegate extends WatchUi.PickerDelegate {

    var index;

    function initialize(idx) {
        PickerDelegate.initialize();
        index = idx;
    }

    function onAccept(values) {
        // Picker passes one value per pattern item, INCLUDING static
        // Drawables. Our pattern is [hourFactory, separator, minuteFactory],
        // so the minute lives at index 2, not 1.
        var hour = values[0];
        var minute = values[2];
        var list = RemindersStore.all();
        if (index >= 0 && index < list.size()) {
            var r = list[index];
            RemindersStore.update(index, hour, minute, r["on"]);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onCancel() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

//
// Generic numeric PickerFactory: produces values from start to stop in
// `step` increments and renders them with the given format string.
//
class NumberFactory extends WatchUi.PickerFactory {

    hidden var mStart as Lang.Number;
    hidden var mStop as Lang.Number;
    hidden var mStep as Lang.Number;
    hidden var mFormat as Lang.String;

    function initialize(start as Lang.Number, stop as Lang.Number, step as Lang.Number, fmt as Lang.String) {
        PickerFactory.initialize();
        mStart = start;
        mStop = stop;
        mStep = step;
        mFormat = fmt;
    }

    function getSize() as Lang.Number {
        return ((mStop - mStart) / mStep) + 1;
    }

    // Parent signature returns Object?; we must not narrow it here.
    function getValue(index as Lang.Number) as Lang.Object? {
        return mStart + index * mStep;
    }

    // Parent signature returns Drawable?; we must not narrow it here.
    // The `selected` flag is the standard Connect IQ convention for
    // highlighting the currently focused value in a Picker column.
    function getDrawable(index as Lang.Number, selected as Lang.Boolean) as WatchUi.Drawable? {
        var value = mStart + index * mStep;
        return new WatchUi.Text({
            :text => value.format(mFormat),
            :color => selected ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY,
            :font => Graphics.FONT_NUMBER_MEDIUM,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => WatchUi.LAYOUT_VALIGN_CENTER
        });
    }
}
