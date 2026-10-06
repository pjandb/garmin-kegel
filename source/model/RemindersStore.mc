using Toybox.Application;
using Toybox.Lang;

//
// Persistent list of workout reminders, backed by Application.Storage.
//
// Each reminder: { "h" => Number 0..23, "m" => Number 0..59, "on" => Boolean }
// Stored in insertion order and addressed by array index; RemindersView
// sorts by time for display only. No two reminders share a time, and the
// list is capped at MAX_REMINDERS.
//
// Every write re-registers the next background event (ReminderScheduler).
// The module is in the background scope because the service reads it.
//
(:background)
module RemindersStore {

    const KEY = "reminders";
    const MAX_REMINDERS = 10;
    // Index the time pickers pass around to mean "create a reminder".
    const NEW = -1;

    function all() as Lang.Array<Lang.Dictionary> {
        var cleaned = [] as Lang.Array<Lang.Dictionary>;
        var v = Application.Storage.getValue(KEY);
        if (!(v instanceof Lang.Array)) {
            return cleaned;
        }
        var arr = v as Lang.Array;
        // Defensive: drop any entries that don't have the shape above. A
        // previous bug stored a Drawable into the minute slot, which crashes
        // any downstream .format() call. Cleaning up on read also self-heals
        // existing corrupt data without requiring the user to reinstall.
        for (var i = 0; i < arr.size(); i++) {
            var entry = arr[i];
            if (entry instanceof Lang.Dictionary && isValid(entry as Lang.Dictionary)) {
                cleaned.add(entry as Lang.Dictionary);
            }
        }
        if (cleaned.size() != arr.size()) {
            Application.Storage.setValue(KEY, cleaned as Lang.Array<Application.Storage.ValueType>);
        }
        return cleaned;
    }

    function isValid(r as Lang.Dictionary) as Lang.Boolean {
        var h = r["h"];
        var m = r["m"];
        if (!(h instanceof Lang.Number) || !(m instanceof Lang.Number)
            || !(r["on"] instanceof Lang.Boolean)) {
            return false;
        }
        var hour = h as Lang.Number;
        var minute = m as Lang.Number;
        return hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59;
    }

    function save(list as Lang.Array<Lang.Dictionary>) as Void {
        Application.Storage.setValue(KEY, list as Lang.Array<Application.Storage.ValueType>);
        ReminderScheduler.schedule(list);
    }

    function isFull() as Lang.Boolean {
        return all().size() >= MAX_REMINDERS;
    }

    // Index of the reminder set for this time, or -1.
    function indexOfTime(list as Lang.Array<Lang.Dictionary>, hour as Lang.Number, minute as Lang.Number) as Lang.Number {
        for (var i = 0; i < list.size(); i++) {
            if (list[i]["h"] == hour && list[i]["m"] == minute) {
                return i;
            }
        }
        return -1;
    }

    // Adds an enabled reminder. A time that already exists is switched on
    // instead of duplicated. Returns false only when the list is full.
    function add(hour as Lang.Number, minute as Lang.Number) as Lang.Boolean {
        var list = all();
        var existing = indexOfTime(list, hour, minute);
        if (existing >= 0) {
            list[existing] = { "h" => hour, "m" => minute, "on" => true };
        } else if (list.size() >= MAX_REMINDERS) {
            return false;
        } else {
            list.add({ "h" => hour, "m" => minute, "on" => true });
        }
        save(list);
        return true;
    }

    // Returns false, changing nothing, if another reminder has this time.
    function setTime(index as Lang.Number, hour as Lang.Number, minute as Lang.Number) as Lang.Boolean {
        var list = all();
        if (index < 0 || index >= list.size()) {
            return false;
        }
        var existing = indexOfTime(list, hour, minute);
        if (existing >= 0) {
            return existing == index;
        }
        list[index] = { "h" => hour, "m" => minute, "on" => list[index]["on"] };
        save(list);
        return true;
    }

    function setEnabled(index as Lang.Number, enabled as Lang.Boolean) as Void {
        var list = all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        list[index] = { "h" => list[index]["h"], "m" => list[index]["m"], "on" => enabled };
        save(list);
    }

    function remove(index as Lang.Number) as Void {
        var list = all();
        if (index < 0 || index >= list.size()) {
            return;
        }
        var updated = [] as Lang.Array<Lang.Dictionary>;
        for (var i = 0; i < list.size(); i++) {
            if (i != index) {
                updated.add(list[i]);
            }
        }
        save(updated);
    }
}
