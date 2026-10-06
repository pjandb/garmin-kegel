using Toybox.Lang;
using Toybox.WatchUi;

//
// Editor for a single reminder. Three rows: Time, Enabled, Delete.
// Time tap opens TimePickerView; toggle flips
// enabled in place; delete removes the reminder and pops back to
// RemindersView.
//
// The reminder is identified by its integer index in RemindersStore. The
// rows are fixed, so refresh() only rewrites their sub-labels from storage;
// it runs whenever the editor is shown so a time picked in the sub-views
// shows up, without resetting the scroll position.
//
class ReminderEditView extends WatchUi.Menu2 {

    hidden var index as Lang.Number;
    hidden var timeItem as WatchUi.MenuItem;
    hidden var toggleItem as WatchUi.MenuItem;

    function initialize(idx as Lang.Number) {
        index = idx;
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuReminders) as Lang.String });
        timeItem = new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderTime) as Lang.String,
            null, :time, null
        );
        toggleItem = new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderEnabled) as Lang.String,
            null, :toggle, null
        );
        addItem(timeItem);
        addItem(toggleItem);
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ReminderDelete) as Lang.String,
            null, :delete, null
        ));
        refresh();
    }

    function refresh() as Void {
        var list = RemindersStore.all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var r = list[index];
        timeItem.setSubLabel(Format.clock(r["h"] as Lang.Number, r["m"] as Lang.Number));
        toggleItem.setSubLabel(WatchUi.loadResource(
            r["on"] == true ? Rez.Strings.LabelOn : Rez.Strings.LabelOff
        ) as Lang.String);
    }

    function onShow() as Void {
        refresh();
    }
}

class ReminderEditDelegate extends WatchUi.Menu2InputDelegate {

    hidden var index as Lang.Number;
    hidden var view as ReminderEditView;

    function initialize(idx as Lang.Number, ownerView as ReminderEditView) {
        Menu2InputDelegate.initialize();
        index = idx;
        view = ownerView;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        var list = RemindersStore.all();
        if (id == :delete) {
            RemindersStore.remove(index);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        if (index < 0 || index >= list.size()) {
            return;
        }
        var r = list[index];
        if (id == :time) {
            var picker = new TimePickerView(r["h"] as Lang.Number, r["m"] as Lang.Number);
            WatchUi.pushView(
                picker,
                new TimePickerDelegate(index, picker),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :toggle) {
            RemindersStore.setEnabled(index, !(r["on"] as Lang.Boolean));
            view.refresh();
            WatchUi.requestUpdate();
        }
    }
}
