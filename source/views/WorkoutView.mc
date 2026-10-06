using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Lang;

//
// Active workout view.
//
// The view is intentionally minimal so the workout remains usable even
// without looking at the screen — vibration is the primary cue. When the
// screen is on, it shows: large countdown number (center), phase label
// (top, or PAUSED), and an outer progress ring tracking elapsed time over
// the preset's total time.
//
// Lifecycle:
//   onShow  -> engine.start(), which begins or resumes, unless the user
//              paused the workout themselves
//   onHide  -> engine.pause() (timer must not fire after view is gone)
// So anything that covers the view suspends the workout and uncovering it
// carries on from the same second.
//
class WorkoutView extends WatchUi.View {

    var engine as WorkoutEngine;
    hidden var saved as Lang.Boolean;
    hidden var userPaused as Lang.Boolean;

    function initialize(presetDef as Preset.PresetDef) {
        View.initialize();
        engine = new WorkoutEngine(presetDef, method(:onEngineChange));
        saved = false;
        userPaused = false;
    }

    function onShow() as Void {
        if (!userPaused) {
            engine.start();
        }
    }

    function onHide() as Void {
        engine.pause();
    }

    function togglePause() as Void {
        if (engine.isFinished()) {
            return;
        }
        userPaused = !userPaused;
        if (userPaused) {
            engine.pause();
        } else {
            engine.start();
        }
        WatchUi.requestUpdate();
    }

    // Engine listener — fired on every state change (phase transition + tick).
    function onEngineChange() as Void {
        if (engine.isFinished()) {
            var name = WatchUi.loadResource(engine.preset.nameId) as Lang.String;
            if (!saved) {
                saved = true;
                HistoryStore.record(name, engine.elapsedSec);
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

        // Phase label (top third)
        dc.setColor(phaseColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            h / 4,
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
        var radius = (cx < cy ? cx : cy) - 4;

        // Background ring (dim grey)
        dc.setPenWidth(6);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, radius);

        // Filled progress arc — start at 12 o'clock (90 deg), go clockwise.
        // The end angle is kept in 0..359; a zero sweep draws nothing and a
        // full one is a circle, since drawArc with equal angles is ambiguous.
        var sweep = (360.0 * engine.progressFraction()).toNumber();
        if (sweep <= 0) {
            return;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (sweep >= 360) {
            dc.drawCircle(cx, cy, radius);
            return;
        }
        dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, (90 - sweep + 360) % 360);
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
