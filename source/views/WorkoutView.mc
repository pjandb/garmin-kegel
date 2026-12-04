using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;

//
// Active workout view.
//
// The view is intentionally minimal so the workout remains usable even
// without looking at the screen — vibration is the primary cue. When the
// screen is on, it shows: large countdown number (center), phase label
// (top, or PAUSED), and an outer progress ring tracking elapsed time over
// the preset's total time. The filled part of the ring is in the phase
// colour and glows inward, the glow wrapping around its ends.
//
// Lifecycle:
//   onShow  -> engine.start(), which begins or resumes, unless the user
//              paused the workout themselves
//   onHide  -> engine.pause() (timer must not fire after view is gone)
// So anything that covers the view suspends the workout and uncovering it
// carries on from the same second.
//
// With "Save activity" on in Settings, an ActivityLog records the workout
// as a Garmin activity alongside the engine: it runs and pauses with it,
// is saved on completion and discarded by abandon().
//
class WorkoutView extends WatchUi.View {

    // Progress ring: its stroke width, and the glow under the filled part,
    // which reaches GLOW_STEPS * GLOW_STEP_WIDTH pixels toward the centre.
    // Pixel sizes are for a screen REFERENCE_SIZE across and scale with it.
    static const REFERENCE_SIZE = 390;
    static const RING_WIDTH = 6;
    static const GLOW_STEPS = 5;
    static const GLOW_STEP_WIDTH = 4;

    var engine as WorkoutEngine;
    hidden var saved as Lang.Boolean;
    hidden var userPaused as Lang.Boolean;
    hidden var activity as ActivityLog?;

    function initialize(presetDef as Preset.PresetDef) {
        View.initialize();
        engine = new WorkoutEngine(presetDef, method(:onEngineChange));
        saved = false;
        userPaused = false;
        activity = (SettingsStore.saveActivity() && ActivityLog.isSupported())
            ? new ActivityLog(WatchUi.loadResource(Rez.Strings.AppName) as Lang.String)
            : null;
    }

    function onShow() as Void {
        if (!userPaused) {
            run();
        }
    }

    function onHide() as Void {
        halt();
    }

    // Ends the workout for good without recording it anywhere.
    function abandon() as Void {
        engine.abandon();
        var a = activity;
        if (a != null) {
            a.discard();
        }
    }

    function togglePause() as Void {
        if (engine.isFinished()) {
            return;
        }
        userPaused = !userPaused;
        if (userPaused) {
            halt();
        } else {
            run();
        }
        WatchUi.requestUpdate();
    }

    // Starts or resumes the workout and its activity recording. The engine
    // ignores this once the workout is over, and so does the ActivityLog.
    hidden function run() as Void {
        engine.start();
        var a = activity;
        if (a != null && !engine.isFinished()) {
            a.resume();
        }
    }

    hidden function halt() as Void {
        engine.pause();
        var a = activity;
        if (a != null) {
            a.pause();
        }
    }

    // Engine listener — fired on every state change (phase transition + tick).
    function onEngineChange() as Void {
        if (engine.isFinished()) {
            var name = WatchUi.loadResource(engine.preset.nameId) as Lang.String;
            if (!saved) {
                saved = true;
                HistoryStore.record(name, engine.elapsedSec);
                var a = activity;
                if (a != null) {
                    a.finish();
                }
            }
            WatchUi.switchToView(
                new WorkoutCompleteView(name, HistoryStore.total()),
                new WorkoutCompleteDelegate(),
                WatchUi.SLIDE_LEFT
            );
            return;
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

        var phase = engine.currentPhase();
        if (phase == null) {
            return;
        }

        var phaseColor = userPaused ? Graphics.COLOR_LT_GRAY : colorForPhase(phase.type);
        var phaseLabel = userPaused
            ? WatchUi.loadResource(Rez.Strings.WorkoutPaused) as Lang.String
            : labelForPhase(phase.type);

        // Outer progress ring
        drawProgressRing(dc, cx, cy, phaseColor);

        // Phase label, a quarter of the way down, or higher on watches
        // whose countdown font is tall enough to reach it there.
        var labelY = cy - (dc.getFontHeight(Graphics.FONT_NUMBER_THAI_HOT) + dc.getFontHeight(Graphics.FONT_MEDIUM)) / 2;
        if (labelY > h / 4) {
            labelY = h / 4;
        }
        dc.setColor(phaseColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            labelY,
            Graphics.FONT_MEDIUM,
            phaseLabel,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Countdown number (center, very large)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            cy,
            Graphics.FONT_NUMBER_THAI_HOT,
            engine.secondsLeft.toString(),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    hidden function drawProgressRing(dc as Graphics.Dc, cx as Lang.Number, cy as Lang.Number, color as Graphics.ColorType) as Void {
        var half = cx < cy ? cx : cy;
        var ringWidth = scaled(RING_WIDTH, half * 2);
        var glowStep = scaled(GLOW_STEP_WIDTH, half * 2);
        var radius = half - ringWidth / 2 - 1;

        // Background ring (dim grey)
        dc.setPenWidth(ringWidth);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, radius);

        // Filled progress arc — start at 12 o'clock (90 deg), go clockwise.
        var sweep = (360.0 * engine.progressFraction()).toNumber();
        if (sweep <= 0) {
            return;
        }

        // Glow: the same arc in wider, dimmer strokes under the real one,
        // widest and dimmest first, so the colour fades toward the centre.
        // It wraps around both ends; the ring itself starts square at the
        // top and is rounded only at its moving end.
        for (var i = GLOW_STEPS; i >= 1; i--) {
            dc.setColor(dim(color, GLOW_STEPS + 1 - i, (GLOW_STEPS + 1) * 2), Graphics.COLOR_TRANSPARENT);
            drawSweep(dc, cx, cy, radius, sweep, ringWidth + i * glowStep * 2, true);
        }

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        drawSweep(dc, cx, cy, radius, sweep, ringWidth, false);
    }

    // An arc of the given stroke width whose moving end is rounded by a
    // disc of the stroke's width; roundStart does the same for the fixed
    // end at 12 o'clock. The end angle is kept in 0..359; a full sweep is
    // a circle, since drawArc with equal angles is ambiguous. The disc's
    // centre is rounded to the nearest pixel: truncating pulls both
    // coordinates toward the screen centre and bends the tip inward.
    hidden function drawSweep(dc as Graphics.Dc, cx as Lang.Number, cy as Lang.Number, radius as Lang.Number,
            sweep as Lang.Number, width as Lang.Number, roundStart as Lang.Boolean) as Void {
        dc.setPenWidth(width);
        if (sweep >= 360) {
            dc.drawCircle(cx, cy, radius);
            return;
        }
        dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, (90 - sweep + 360) % 360);

        var end = Math.toRadians(90 - sweep);
        if (roundStart) {
            dc.fillCircle(cx, cy - radius, width / 2);
        }
        dc.fillCircle(
            cx + Math.round(radius * Math.cos(end)).toNumber(),
            cy - Math.round(radius * Math.sin(end)).toNumber(),
            width / 2
        );
    }

    // px on a REFERENCE_SIZE screen, as pixels on one of the given size.
    hidden function scaled(px as Lang.Number, size as Lang.Number) as Lang.Number {
        return (px * size + REFERENCE_SIZE / 2) / REFERENCE_SIZE;
    }

    // color at num/den of its brightness.
    hidden function dim(color as Graphics.ColorType, num as Lang.Number, den as Lang.Number) as Lang.Number {
        var c = color as Lang.Number;
        var r = ((c >> 16) & 0xFF) * num / den;
        var g = ((c >> 8) & 0xFF) * num / den;
        var b = (c & 0xFF) * num / den;
        return (r << 16) | (g << 8) | b;
    }

    hidden function colorForPhase(type as Lang.Number) as Graphics.ColorType {
        if (type == Preset.PHASE_SQUEEZE) { return Graphics.COLOR_RED; }
        if (type == Preset.PHASE_RELAX)   { return Graphics.COLOR_GREEN; }
        if (type == Preset.PHASE_REST)    { return Graphics.COLOR_BLUE; }
        return Graphics.COLOR_WHITE; // READY
    }

    hidden function labelForPhase(type as Lang.Number) as Lang.String {
        var id;
        if (type == Preset.PHASE_SQUEEZE)    { id = Rez.Strings.PhaseSqueeze; }
        else if (type == Preset.PHASE_RELAX) { id = Rez.Strings.PhaseRelax; }
        else if (type == Preset.PHASE_REST)  { id = Rez.Strings.PhaseRest; }
        else                                  { id = Rez.Strings.PhaseReady; }
        return WatchUi.loadResource(id) as Lang.String;
    }
}
