using Toybox.Application;
using Toybox.Lang;
using Toybox.Time;

//
// Persistent log of completed workouts, backed by Application.Storage.
//
// Each entry: { "ts" => epoch_seconds, "name" => preset_name, "dur" => seconds }
// Newest first. Capped at MAX_ENTRIES to keep storage small.
//
// The number of workouts ever completed is kept separately under "total",
// since the log forgets entries past the cap. clear() resets both.
//
module HistoryStore {

    const KEY = "history";
    const TOTAL_KEY = "total";
    const MAX_ENTRIES = 50;

    function record(presetName as Lang.String, durationSec as Lang.Number) as Void {
        var entries = all();
        // Read before the log is written: without a stored count, total()
        // falls back to the size of the log.
        var count = total() + 1;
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
        Application.Storage.setValue(TOTAL_KEY, count);
    }

    // Workouts completed since the history was last cleared. Installs from
    // before the count existed start from the size of the log.
    function total() as Lang.Number {
        var v = Application.Storage.getValue(TOTAL_KEY);
        if (v instanceof Lang.Number && (v as Lang.Number) >= 0) {
            return v as Lang.Number;
        }
        return all().size();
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
        Application.Storage.deleteValue(TOTAL_KEY);
    }
}
