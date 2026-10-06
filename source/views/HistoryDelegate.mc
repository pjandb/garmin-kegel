using Toybox.Lang;
using Toybox.WatchUi;

//
// Entries are read-only; only the "Clear history" row reacts. Back is
// handled automatically by Menu2InputDelegate.
//
class HistoryDelegate extends WatchUi.Menu2InputDelegate {

    hidden var view as HistoryView;

    function initialize(ownerView as HistoryView) {
        Menu2InputDelegate.initialize();
        view = ownerView;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :clear) {
            WatchUi.pushView(
                new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.HistoryClearPrompt) as Lang.String),
                new ClearHistoryDelegate(view),
                WatchUi.SLIDE_IMMEDIATE
            );
        }
    }
}

class ClearHistoryDelegate extends WatchUi.ConfirmationDelegate {

    hidden var view as HistoryView;

    function initialize(ownerView as HistoryView) {
        ConfirmationDelegate.initialize();
        view = ownerView;
    }

    function onResponse(response as WatchUi.Confirm) as Lang.Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            HistoryStore.clear();
            view.rebuild();
        }
        return true;
    }
}
