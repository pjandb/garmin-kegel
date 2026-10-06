using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

//
// Time entry for a reminder, drawn to look like the watch's own alarm
// time screen: "Set Hours" / "Set Minutes" under the same glow as the
// app's menu titles, the time large in the middle with a blue line under
// the part being set, the next value above it and the previous one
// below, and a green check beside the start button.
//
// Up, or a swipe down, or a tap above the time moves to the value shown
// above; down, a swipe up or a tap below moves to the one below. Start
// or a tap on the time confirms: the hour first, then the minute, which
// saves. Back returns from the minute to the hour, and from the hour
// discards the change.
//
// Always 24-hour, whatever the watch's clock setting, and minutes move in
// 5-minute steps. Storage is written once, when the minute is confirmed:
// a new reminder is added, or the edited one gets its new time. A time
// that another reminder already has is not saved.
//
class TimePickerView extends WatchUi.View {

    static const FIELD_HOUR = 0;
    static const FIELD_MINUTE = 1;

    static const MINUTE_STEP = 5;

    // Angle of the start button on the bezel, in degrees counter-clockwise
    // from 3 o'clock.
    static const START_BUTTON_ANGLE = 30;

    // Edge colour of the FR570's menu title glow (nlist_header_glow.png in
    // the device profile).
    static const COLOR_GLOW = 0x164F53;
    static const COLOR_LINE = 0x00AAFF;
    static const COLOR_CONFIRM = 0x00DD77;

    hidden var hour as Lang.Number;
    hidden var minute as Lang.Number;
    hidden var field as Lang.Number;

    function initialize(startHour as Lang.Number, startMinute as Lang.Number) {
        View.initialize();
        hour = startHour;
        minute = startMinute - startMinute % MINUTE_STEP;
        field = FIELD_HOUR;
    }

    // value moved by delta, wrapping within 0 .. count - 1.
    static function wrap(value as Lang.Number, delta as Lang.Number, count as Lang.Number) as Lang.Number {
        return ((value + delta) % count + count) % count;
    }

    function getHour() as Lang.Number {
        return hour;
    }

    function getMinute() as Lang.Number {
        return minute;
    }

    function getField() as Lang.Number {
        return field;
    }

    function setField(newField as Lang.Number) as Void {
        field = newField;
        WatchUi.requestUpdate();
    }

    // Moves the part being set one step up (+1) or down (-1).
    function step(direction as Lang.Number) as Void {
        if (field == FIELD_HOUR) {
            hour = wrap(hour, direction, 24);
        } else {
            minute = wrap(minute, direction * MINUTE_STEP, 60);
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        drawGlow(dc, cx, h * 15 / 100);
        drawConfirmHint(dc, cx, cy);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx, h * 14 / 100, Graphics.FONT_TINY,
            WatchUi.loadResource(field == FIELD_HOUR ? Rez.Strings.ReminderHour : Rez.Strings.ReminderMinute) as Lang.String,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // The time, with the ":" on the centre line.
        var big = Graphics.FONT_NUMBER_MILD;
        var hourText = hour.format("%02d");
        var minuteText = minute.format("%02d");
        var colonHalf = dc.getTextWidthInPixels(":", big) / 2;
        var top = cy - dc.getFontHeight(big) / 2;
        dc.drawText(cx - colonHalf, top, big, hourText, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(cx, top, big, ":", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + colonHalf, top, big, minuteText, Graphics.TEXT_JUSTIFY_LEFT);

        // Line under the part being set, just below the digits' baseline.
        var fieldW = dc.getTextWidthInPixels(field == FIELD_HOUR ? hourText : minuteText, big);
        var fieldX = field == FIELD_HOUR ? cx - colonHalf - fieldW : cx + colonHalf;
        var lineY = top + Graphics.getFontAscent(big) + h * 2 / 100;
        dc.setColor(COLOR_LINE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(fieldX, lineY, fieldW, 3);

        // Neighbouring values: the next one above, the previous one below.
        var above = field == FIELD_HOUR ? wrap(hour, 1, 24) : wrap(minute, MINUTE_STEP, 60);
        var below = field == FIELD_HOUR ? wrap(hour, -1, 24) : wrap(minute, -MINUTE_STEP, 60);
        var offset = lineY - cy + dc.getFontHeight(Graphics.FONT_TINY);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            fieldX + fieldW / 2, cy - offset, Graphics.FONT_TINY, above.format("%02d"),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.drawText(
            fieldX + fieldW / 2, cy + offset, Graphics.FONT_TINY, below.format("%02d"),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // The glow the system draws behind a menu title: brightest at the top
    // of the bezel and fading to black within `depth`, along contours that
    // curve half as tightly as the bezel, so it thins out toward the sides
    // instead of running down them. Built from discs twice the screen's
    // radius, each darker and a little lower than the one before.
    hidden function drawGlow(dc as Graphics.Dc, cx as Lang.Number, depth as Lang.Number) as Void {
        var steps = 12;
        var radius = cx * 2;
        dc.setColor(COLOR_GLOW, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, cx * 2, depth * 2);
        for (var i = 1; i <= steps; i++) {
            var level = steps - i;
            var r = ((COLOR_GLOW >> 16) & 0xFF) * level / steps;
            var g = ((COLOR_GLOW >> 8) & 0xFF) * level / steps;
            var b = (COLOR_GLOW & 0xFF) * level / steps;
            dc.setColor((r << 16) | (g << 8) | b, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, depth * i / steps + radius, radius);
        }
    }

    // Green arc on the bezel at the start button, and a check beside it.
    hidden function drawConfirmHint(dc as Graphics.Dc, cx as Lang.Number, cy as Lang.Number) as Void {
        var pen = cx * 4 / 100 + 1;
        dc.setColor(COLOR_CONFIRM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        dc.drawArc(cx, cy, cx - pen / 2, Graphics.ARC_COUNTER_CLOCKWISE, START_BUTTON_ANGLE - 9, START_BUTTON_ANGLE + 9);

        var angle = Math.toRadians(START_BUTTON_ANGLE);
        var x = cx + (cx * 82 / 100 * Math.cos(angle)).toNumber();
        var y = cy - (cx * 82 / 100 * Math.sin(angle)).toNumber();
        var s = cx * 5 / 100;
        dc.setPenWidth(3);
        dc.drawLine(x - s, y, x - s / 3, y + s * 2 / 3);
        dc.drawLine(x - s / 3, y + s * 2 / 3, x + s, y - s * 2 / 3);
        dc.setPenWidth(1);
    }
}

class TimePickerDelegate extends WatchUi.BehaviorDelegate {

    hidden var index as Lang.Number;  // reminder being edited, or RemindersStore.NEW
    hidden var view as TimePickerView;

    function initialize(idx as Lang.Number, ownerView as TimePickerView) {
        BehaviorDelegate.initialize();
        index = idx;
        view = ownerView;
    }

    // Up button or swipe down: the value shown above.
    function onPreviousPage() as Lang.Boolean {
        view.step(1);
        return true;
    }

    // Down button or swipe up: the value shown below.
    function onNextPage() as Lang.Boolean {
        view.step(-1);
        return true;
    }

    // A tap on the upper or lower part of the screen steps like the
    // buttons; a tap on the time confirms.
    function onTap(clickEvent as WatchUi.ClickEvent) as Lang.Boolean {
        var y = clickEvent.getCoordinates()[1];
        var h = System.getDeviceSettings().screenHeight;
        if (y < h * 40 / 100) {
            view.step(1);
        } else if (y > h * 62 / 100) {
            view.step(-1);
        } else {
            confirm();
        }
        return true;
    }

    function onSelect() as Lang.Boolean {
        confirm();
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
        if (view.getField() == TimePickerView.FIELD_MINUTE) {
            view.setField(TimePickerView.FIELD_HOUR);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    hidden function confirm() as Void {
        if (view.getField() == TimePickerView.FIELD_HOUR) {
            view.setField(TimePickerView.FIELD_MINUTE);
            return;
        }
        if (index == RemindersStore.NEW) {
            RemindersStore.add(view.getHour(), view.getMinute());
        } else if (!RemindersStore.setTime(index, view.getHour(), view.getMinute()) && (WatchUi has :showToast)) {
            WatchUi.showToast(WatchUi.loadResource(Rez.Strings.ReminderExists) as Lang.String, null);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
