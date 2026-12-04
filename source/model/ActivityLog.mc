using Toybox.Activity;
using Toybox.ActivityRecording;
using Toybox.Lang;

//
// Records a workout as a Garmin activity, so it appears in the watch's
// activity history and syncs to Garmin Connect. Used only when the user
// turned on "Save activity" in Settings (SettingsStore.saveActivity()).
//
// It follows the engine: resume() with every engine.start(), pause() with
// every engine.pause(), so the activity's timer time matches the engine's
// active time. finish() saves it when the workout completes; discard()
// throws it away when the user stops early, so, as in the app's own
// history, only completed workouts are kept. After either, every call
// does nothing.
//
// What the activity holds beyond the time is up to the watch: it records
// wrist heart rate and its calorie estimate during any activity, and the
// SDK has no option to leave them out. The sport type decides where the
// watch files the activity; SPORT is the one place to change it.
//
// Needs the Fit permission.
//
class ActivityLog {

    const SPORT = Activity.SPORT_GENERIC;
    const SUB_SPORT = Activity.SUB_SPORT_GENERIC;

    hidden var name as Lang.String;
    hidden var session as ActivityRecording.Session?;
    hidden var closed as Lang.Boolean;

    // activityName is shown in the watch's activity list; keep it to 15
    // characters, the length every watch is guaranteed to show.
    function initialize(activityName as Lang.String) {
        name = activityName;
        session = null;
        closed = false;
    }

    // Whether this watch can record an activity from an app.
    static function isSupported() as Lang.Boolean {
        return Toybox has :ActivityRecording;
    }

    // Starts the recording on the first call, resumes it afterwards.
    function resume() as Void {
        if (closed) {
            return;
        }
        var s = session;
        if (s == null) {
            s = ActivityRecording.createSession({
                :name => name,
                :sport => SPORT,
                :subSport => SUB_SPORT
            });
            session = s;
        }
        if (!s.isRecording()) {
            s.start();
        }
    }

    function pause() as Void {
        var s = session;
        if (s != null && !closed && s.isRecording()) {
            s.stop();
        }
    }

    function finish() as Void {
        var s = session;
        if (s != null && !closed) {
            pause();
            s.save();
        }
        close();
    }

    function discard() as Void {
        var s = session;
        if (s != null && !closed) {
            pause();
            s.discard();
        }
        close();
    }

    hidden function close() as Void {
        closed = true;
        session = null;
    }
}
