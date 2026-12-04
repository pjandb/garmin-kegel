using Toybox.WatchUi;

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :start) {
            WatchUi.pushView(
                new PresetSelectView(),
                new PresetSelectDelegate(),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :history) {
            var historyView = new HistoryView();
            WatchUi.pushView(
                historyView,
                new HistoryDelegate(historyView),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :reminders) {
            WatchUi.pushView(
                new RemindersView(),
                new RemindersDelegate(),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :settings) {
            WatchUi.pushView(
                new SettingsView(),
                new SettingsDelegate(),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :about) {
            WatchUi.pushView(
                new AboutView(),
                new AboutDelegate(),
                WatchUi.SLIDE_LEFT
            );
        }
    }
}
