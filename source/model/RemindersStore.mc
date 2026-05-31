using Toybox.Application;
using Toybox.Lang;

//
// Persistent list of workout reminders, backed by Application.Storage.
//
// Each reminder: { "h" => Number 0..23, "m" => Number 0..59, "on" => Boolean }
// Order kept stable (insertion order); UI may sort for display.
//
module RemindersStore {

    const KEY = "reminders";

    function all() {
        var v = Application.Storage.getValue(KEY);
        if (!(v instanceof Lang.Array)) {
            return [];
        }
        var arr = v as Lang.Array;
        // Defensive: drop any entries whose h/m aren't Numbers. A previous
        // bug stored a Drawable into the minute slot, which crashes any
        // downstream .format() call. Cleaning up on read also self-heals
        // existing corrupt data without requiring the user to reinstall.
        var cleaned = [];
        for (var i = 0; i < arr.size(); i++) {
            var entry = arr[i];
            if (entry instanceof Lang.Dictionary) {
                var r = entry as Lang.Dictionary;
                if (r["h"] instanceof Lang.Number
                    && r["m"] instanceof Lang.Number) {
                    cleaned.add(r);
                }
            }
        }
        if (cleaned.size() != arr.size()) {
            Application.Storage.setValue(KEY, cleaned);
        }
        return cleaned;
    }

    function save(list) {
        Application.Storage.setValue(KEY, list);
    }

    function add(hour, minute) {
        var list = all();
        list.add({ "h" => hour, "m" => minute, "on" => true });
        save(list);
    }

    function update(index, hour, minute, enabled) {
        var list = all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        list[index] = { "h" => hour, "m" => minute, "on" => enabled };
        save(list);
    }

    function remove(index) {
        var list = all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var updated = [];
        for (var i = 0; i < list.size(); i++) {
            if (i != index) {
                updated.add(list[i]);
            }
        }
        save(updated);
    }

    function formatTime(hour, minute) {
        return hour.format("%02d") + ":" + minute.format("%02d");
    }
}
