using Toybox.Application;
using Toybox.Lang;
using Toybox.Time;

//
// Persistent log of completed workouts, backed by Application.Storage.
//
// Each entry: { "ts" => epoch_seconds, "name" => preset_name, "dur" => seconds }
// Newest first. Capped at MAX_ENTRIES to keep storage small.
//
module HistoryStore {

    const KEY = "history";
    const MAX_ENTRIES = 50;

    function record(presetName, durationSec) {
        var entries = all();
        var entry = {
            "ts"   => Time.now().value(),
            "name" => presetName,
            "dur"  => durationSec
        };
        var updated = [ entry ];
        for (var i = 0; i < entries.size() && updated.size() < MAX_ENTRIES; i++) {
            updated.add(entries[i]);
        }
        Application.Storage.setValue(KEY, updated);
    }

    function all() {
        var v = Application.Storage.getValue(KEY);
        if (v == null) {
            return [];
        }
        return v;
    }

    function clear() {
        Application.Storage.deleteValue(KEY);
    }
}
