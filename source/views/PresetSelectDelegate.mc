using Toybox.WatchUi;

class PresetSelectDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var presetDef = item.getId();
        var view = new WorkoutView(presetDef);
        WatchUi.pushView(
            view,
            new WorkoutDelegate(view.engine),
            WatchUi.SLIDE_LEFT
        );
    }
}
