using Toybox.WatchUi;

//
// History list is read-only — the delegate accepts taps as no-ops; back
// is handled automatically by Menu2InputDelegate.
//
class HistoryDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        // No-op: entries are not interactive in MVP.
    }
}
