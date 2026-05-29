using Toybox.WatchUi;

//
// Top-level menu: Start workout / History / About.
// Built on Menu2 so it adapts automatically to the device's native
// menu styling (touch + buttons on FR570).
//
class MainMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.AppName) });
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuStart), null, :start, null
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuHistory), null, :history, null
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuReminders), null, :reminders, null
        ));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.MenuAbout), null, :about, null
        ));
    }
}
