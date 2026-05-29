using Toybox.WatchUi;

//
// Preset picker: Beginner / Intermediate / Advanced.
// Each item carries the PresetDef as its custom id so the delegate can
// hand it straight to the WorkoutView constructor.
//
class PresetSelectView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuStart) });
        var presets = Preset.all();
        for (var i = 0; i < presets.size(); i++) {
            var def = presets[i];
            addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(def.nameId),
                formatDuration(def.totalDuration()),
                def,
                null
            ));
        }
    }

    hidden function formatDuration(seconds) {
        var minutes = (seconds + 30) / 60; // round to nearest minute
        return minutes.toString() + " min";
    }
}
