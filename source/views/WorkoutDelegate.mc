using Toybox.WatchUi;

//
// Input handling for the active workout.
// Back -> abandon engine and pop the view back to preset select.
//
class WorkoutDelegate extends WatchUi.BehaviorDelegate {

    var engine;

    function initialize(eng) {
        BehaviorDelegate.initialize();
        engine = eng;
    }

    function onBack() {
        if (engine != null) {
            engine.abandon();
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
