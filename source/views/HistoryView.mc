using Toybox.Lang;
using Toybox.WatchUi;

//
// Scrollable list of past completed workouts. Each item shows the date as
// the primary label and "<preset> · <duration>" as the sub-label, followed
// by a "Clear history" row that asks for confirmation. When there are no
// entries yet, a single placeholder item is shown.
//
class HistoryView extends WatchUi.Menu2 {

    hidden var shownCount as Lang.Number = -1;

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuHistory) as Lang.String });
        rebuild();
    }

    // Rebuilds the rows if the number of stored entries changed, which
    // here only happens when the history is cleared.
    function rebuild() as Void {
        var entries = HistoryStore.all();
        if (entries.size() == shownCount) {
            return;
        }
        shownCount = entries.size();
        while (deleteItem(0) != null) {
            // keep deleting until empty
        }

        if (entries.size() == 0) {
            addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(Rez.Strings.HistoryEmpty) as Lang.String,
                null, :empty, null
            ));
            return;
        }

        for (var i = 0; i < entries.size(); i++) {
            var e = entries[i];
            addItem(new WatchUi.MenuItem(
                Format.dateTime(e["ts"] as Lang.Number),
                (e["name"] as Lang.String) + " · " + Format.duration(e["dur"] as Lang.Number),
                :entry, null
            ));
        }
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.HistoryClear) as Lang.String,
            null, :clear, null
        ));
    }

    function onShow() as Void {
        rebuild();
    }
}
