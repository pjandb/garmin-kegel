using Toybox.Application;
using Toybox.Lang;

//
// App settings, backed by Application.Storage. One setting so far:
//
//   "saveActivity" => Boolean   save completed workouts as a Garmin
//                               activity (ActivityLog). Off when missing.
//
module SettingsStore {

    const SAVE_ACTIVITY_KEY = "saveActivity";

    function saveActivity() as Lang.Boolean {
        var v = Application.Storage.getValue(SAVE_ACTIVITY_KEY);
        return v instanceof Lang.Boolean && (v as Lang.Boolean);
    }

    function setSaveActivity(on as Lang.Boolean) as Void {
        Application.Storage.setValue(SAVE_ACTIVITY_KEY, on);
    }
}
