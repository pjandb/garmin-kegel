using Toybox.Lang;
using Toybox.WatchUi;

//
// Top-level menu: Start workout / History / Reminders / Settings / About.
// Built on Menu2 so it adapts automatically to the device's native
// menu styling (touch + buttons on FR570).
//
class MainMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.AppName) as Lang.String });
        addRow(Rez.Strings.MenuStart, :start);
        addRow(Rez.Strings.MenuHistory, :history);
        addRow(Rez.Strings.MenuReminders, :reminders);
        addRow(Rez.Strings.MenuSettings, :settings);
        addRow(Rez.Strings.MenuAbout, :about);
    }

    hidden function addRow(label as Lang.ResourceId, id as Lang.Symbol) as Void {
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(label) as Lang.String, null, id, null
        ));
    }
}
