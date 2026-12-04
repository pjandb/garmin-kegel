using Toybox.Lang;
using Toybox.WatchUi;

//
// Input handling for the active workout.
// Select -> pause / resume.
// Back   -> ask before stopping. The workout is suspended while the prompt
//           is up (WorkoutView.onHide) and carries on if the answer is no.
//
class WorkoutDelegate extends WatchUi.BehaviorDelegate {

    hidden var view as WorkoutView;

    function initialize(ownerView as WorkoutView) {
        BehaviorDelegate.initialize();
        view = ownerView;
    }

    function onSelect() as Lang.Boolean {
        view.togglePause();
        return true;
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
        WatchUi.pushView(
            new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.WorkoutStopPrompt) as Lang.String),
            new StopWorkoutDelegate(view),
            WatchUi.SLIDE_IMMEDIATE
        );
        return true;
    }
}

class StopWorkoutDelegate extends WatchUi.ConfirmationDelegate {

    hidden var view as WorkoutView;

    function initialize(workoutView as WorkoutView) {
        ConfirmationDelegate.initialize();
        view = workoutView;
    }

    function onResponse(response as WatchUi.Confirm) as Lang.Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            // Abandon first: the workout view may be shown for an instant
            // as the prompt closes, and must not resume and buzz. This also
            // discards the activity recording, if there is one.
            view.abandon();
            // The prompt pops itself; this pops the workout view under it.
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }
}
