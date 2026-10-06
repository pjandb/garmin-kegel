using Toybox.Lang;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;

//
// Text formatting shared by the screens. Clock times follow the watch's
// 12/24-hour setting.
//
module Format {

    // "21:05", or "9:05 PM" on a 12-hour watch.
    function clock(hour as Lang.Number, minute as Lang.Number) as Lang.String {
        if (System.getDeviceSettings().is24Hour) {
            return hour.format("%02d") + ":" + minute.format("%02d");
        }
        return hour12(hour).toString() + ":" + minute.format("%02d") + " " + meridiem(hour);
    }

    // Hour picker row: "21", or "9 PM" on a 12-hour watch.
    function hourLabel(hour as Lang.Number) as Lang.String {
        if (System.getDeviceSettings().is24Hour) {
            return hour.format("%02d");
        }
        return hour12(hour).toString() + " " + meridiem(hour);
    }

    // "May 29  10:30". The year is added when it is not the current one.
    function dateTime(epochSec as Lang.Number) as Lang.String {
        var info = Gregorian.info(new Time.Moment(epochSec), Time.FORMAT_MEDIUM);
        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var date = info.month + " " + info.day.format("%02d");
        if (info.year != now.year) {
            date += " " + info.year.toString();
        }
        return date + "  " + clock(info.hour, info.min);
    }

    // Exact: "45s", "5m", "2m 8s".
    function duration(seconds as Lang.Number) as Lang.String {
        if (seconds < 60) {
            return seconds.toString() + "s";
        }
        var m = seconds / 60;
        var s = seconds % 60;
        if (s == 0) {
            return m.toString() + "m";
        }
        return m.toString() + "m " + s.toString() + "s";
    }

    // Rounded to the nearest minute: "12 min".
    function minutes(seconds as Lang.Number) as Lang.String {
        return ((seconds + 30) / 60).toString() + " min";
    }

    // "1 workout in total", "12 workouts in total".
    function workoutCount(count as Lang.Number) as Lang.String {
        if (count == 1) {
            return WatchUi.loadResource(Rez.Strings.TotalOne) as Lang.String;
        }
        return Lang.format(WatchUi.loadResource(Rez.Strings.TotalMany) as Lang.String, [ count ]);
    }

    // "Low", "Medium" or "High" for a Haptics.LEVEL_* value.
    function vibeLevel(level as Lang.Number) as Lang.String {
        var id = Rez.Strings.LevelMedium;
        if (level == Haptics.LEVEL_LOW) {
            id = Rez.Strings.LevelLow;
        } else if (level == Haptics.LEVEL_HIGH) {
            id = Rez.Strings.LevelHigh;
        }
        return WatchUi.loadResource(id) as Lang.String;
    }

    function hour12(hour as Lang.Number) as Lang.Number {
        var h = hour % 12;
        return h == 0 ? 12 : h;
    }

    function meridiem(hour as Lang.Number) as Lang.String {
        return WatchUi.loadResource(hour < 12 ? Rez.Strings.LabelAm : Rez.Strings.LabelPm) as Lang.String;
    }
}
