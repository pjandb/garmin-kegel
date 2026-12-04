using Toybox.Lang;
using Toybox.WatchUi;

//
// Settings, from the main menu. One toggle so far: "Save activity", which
// makes every completed workout a Garmin activity (ActivityLog). Off by
// default. The toggle is written to SettingsStore as soon as it is flipped.
//
class SettingsView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuSettings) as Lang.String });
        addItem(new WatchUi.ToggleMenuItem(
            WatchUi.loadResource(Rez.Strings.SettingSaveActivity) as Lang.String,
            WatchUi.loadResource(Rez.Strings.SettingSaveActivitySub) as Lang.String,
            :saveActivity,
            SettingsStore.saveActivity(),
            null
        ));
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :saveActivity && item instanceof WatchUi.ToggleMenuItem) {
            SettingsStore.setSaveActivity((item as WatchUi.ToggleMenuItem).isEnabled());
        }
    }
}
