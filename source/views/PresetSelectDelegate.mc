using Toybox.WatchUi;

class PresetSelectDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var view = new WorkoutView(item.getId() as Preset.PresetDef);
        WatchUi.pushView(
            view,
            new WorkoutDelegate(view),
            WatchUi.SLIDE_LEFT
        );
    }
}
