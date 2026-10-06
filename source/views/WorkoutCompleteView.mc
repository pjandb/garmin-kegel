using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.Graphics;

//
// Shown after the engine fires PHASE_DONE: "Done!" with the preset name
// and the total number of completed workouts under it. Dismissed by the
// delegate on select or back. The session is already in the history by the
// time this is shown, so the total includes it.
//
class WorkoutCompleteView extends WatchUi.View {

    hidden var name as Lang.String;
    hidden var total as Lang.String;

    function initialize(presetName as Lang.String, totalWorkouts as Lang.Number) {
        View.initialize();
        name = presetName;
        total = Format.workoutCount(totalWorkouts);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var cx = dc.getWidth() / 2;
        var titleH = dc.getFontHeight(Graphics.FONT_LARGE);
        var lineH = dc.getFontHeight(Graphics.FONT_TINY);
        var y = (dc.getHeight() - titleH - 2 * lineH) / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            y,
            Graphics.FONT_LARGE,
            WatchUi.loadResource(Rez.Strings.WorkoutComplete) as Lang.String,
            Graphics.TEXT_JUSTIFY_CENTER
        );
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            y + titleH,
            Graphics.FONT_TINY,
            name,
            Graphics.TEXT_JUSTIFY_CENTER
        );
        dc.drawText(
            cx,
            y + titleH + lineH,
            Graphics.FONT_TINY,
            total,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }
}

class WorkoutCompleteDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Lang.Boolean {
        return popToMenu();
    }

    // The start button on watches that give it no select behaviour of
    // its own (the first Venu, D2 Air, D2 Air X10).
    function onKey(keyEvent as WatchUi.KeyEvent) as Lang.Boolean {
        if (keyEvent.getKey() == WatchUi.KEY_ENTER) {
            return onSelect();
        }
        return false;
    }

    function onBack() as Lang.Boolean {
        return popToMenu();
    }

    hidden function popToMenu() as Lang.Boolean {
        // Pop the complete view; underlying preset-select / menu remains.
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
