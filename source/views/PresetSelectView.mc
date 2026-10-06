using Toybox.Lang;
using Toybox.WatchUi;

//
// Preset picker: one row per preset in Preset.all(), with its length.
// Each item carries the PresetDef as its custom id so the delegate can
// hand it straight to the WorkoutView constructor.
//
class PresetSelectView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({ :title => WatchUi.loadResource(Rez.Strings.MenuStart) as Lang.String });
        var presets = Preset.all();
        for (var i = 0; i < presets.size(); i++) {
            var def = presets[i];
            addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(def.nameId) as Lang.String,
                Format.minutes(def.totalDuration()),
                def,
                null
            ));
        }
    }
}
