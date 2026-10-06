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

    function record(presetName as Lang.String, durationSec as Lang.Number) as Void {
        var entries = all();
        var entry = {
            "ts"   => Time.now().value(),
            "name" => presetName,
            "dur"  => durationSec
        };
        var updated = [ entry ] as Lang.Array<Lang.Dictionary>;
        for (var i = 0; i < entries.size() && updated.size() < MAX_ENTRIES; i++) {
            updated.add(entries[i]);
        }
        Application.Storage.setValue(KEY, updated as Lang.Array<Application.Storage.ValueType>);
    }

    // Entries with the wrong shape are skipped rather than handed to the
    // UI, which calls .format() and string concatenation on the fields.
    function all() as Lang.Array<Lang.Dictionary> {
        var cleaned = [] as Lang.Array<Lang.Dictionary>;
        var v = Application.Storage.getValue(KEY);
        if (!(v instanceof Lang.Array)) {
            return cleaned;
        }
        var arr = v as Lang.Array;
        for (var i = 0; i < arr.size(); i++) {
            var entry = arr[i];
            if (entry instanceof Lang.Dictionary) {
                var e = entry as Lang.Dictionary;
                if (e["ts"] instanceof Lang.Number
                    && e["name"] instanceof Lang.String
                    && e["dur"] instanceof Lang.Number) {
                    cleaned.add(e);
                }
            }
        }
        return cleaned;
    }

    function clear() as Void {
        Application.Storage.deleteValue(KEY);
    }
}
