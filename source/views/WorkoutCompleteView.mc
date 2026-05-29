using Toybox.WatchUi;
using Toybox.Graphics;

//
// Shown after the engine fires PHASE_DONE. Auto-dismissed by the delegate
// on any input. History persistence will be wired up in feat/history.
//
class WorkoutCompleteView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            w / 2,
            h / 2,
            Graphics.FONT_LARGE,
            WatchUi.loadResource(Rez.Strings.WorkoutComplete),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }
}

class WorkoutCompleteDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() {
        return popToMenu();
    }

    function onBack() {
        return popToMenu();
    }

    hidden function popToMenu() {
        // Pop the complete view; underlying preset-select / menu remains.
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
