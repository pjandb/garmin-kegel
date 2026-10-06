using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.Graphics;

//
// Shown after the engine fires PHASE_DONE: "Done!" with the preset name
// and session duration under it. Dismissed by the delegate on select or
// back. The session is already in the history by the time this is shown.
//
class WorkoutCompleteView extends WatchUi.View {

    hidden var summary as Lang.String;

    function initialize(presetName as Lang.String, durationSec as Lang.Number) {
        View.initialize();
        summary = presetName + " · " + Format.duration(durationSec);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var cx = dc.getWidth() / 2;
        var titleH = dc.getFontHeight(Graphics.FONT_LARGE);
        var y = (dc.getHeight() - titleH - dc.getFontHeight(Graphics.FONT_TINY)) / 2;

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
            summary,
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

    function onBack() as Lang.Boolean {
        return popToMenu();
    }

    hidden function popToMenu() as Lang.Boolean {
        // Pop the complete view; underlying preset-select / menu remains.
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
