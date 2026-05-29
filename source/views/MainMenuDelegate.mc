using Toybox.WatchUi;

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :start) {
            WatchUi.pushView(
                new PresetSelectView(),
                new PresetSelectDelegate(),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :history) {
            WatchUi.pushView(
                new HistoryView(),
                new HistoryDelegate(),
                WatchUi.SLIDE_LEFT
            );
        } else if (id == :reminders) {
            WatchUi.pushView(
                new RemindersView(),
                new RemindersDelegate(),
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
