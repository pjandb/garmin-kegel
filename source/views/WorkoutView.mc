using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Time;

//
// Active workout view.
//
// The view is intentionally minimal so the workout remains usable even
// without looking at the screen — vibration is the primary cue. When the
// screen is on, it shows: large countdown number (center), phase label
// (top), and an outer progress ring tracking phase index over total phases.
//
// Lifecycle:
//   onShow  -> engine.start()
//   onHide  -> engine.stop() (timer must not fire after view is gone)
//
class WorkoutView extends WatchUi.View {

    var engine;
    hidden var startedAt;
    hidden var saved;

    function initialize(presetDef) {
        View.initialize();
        engine = new WorkoutEngine(presetDef, method(:onEngineChange));
        saved = false;
    }

    function onShow() {
        startedAt = Time.now().value();
        engine.start();
    }

    function onHide() {
        engine.stop();
    }

    // Engine listener — fired on every state change (phase transition + tick).
    function onEngineChange() as Void {
        if (engine.isFinished()) {
            persistIfNeeded();
            WatchUi.switchToView(
                new WorkoutCompleteView(),
                new WorkoutCompleteDelegate(),
                WatchUi.SLIDE_LEFT
            );
            return;
        }
        WatchUi.requestUpdate();
    }

    hidden function persistIfNeeded() {
        if (saved) {
            return;
        }
        saved = true;
        var name = WatchUi.loadResource(engine.preset.nameId);
        var elapsed = Time.now().value() - startedAt;
        HistoryStore.record(name, elapsed);
    }

    function onUpdate(dc) {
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

        var phaseColor = colorForPhase(phase.type);
        var phaseLabel = labelForPhase(phase.type);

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

    function drawProgressRing(dc, cx, cy, color) {
        var radius = (cx < cy ? cx : cy) - 4;
        var fraction = engine.progressFraction();
        if (fraction < 0.0) { fraction = 0.0; }
        if (fraction > 1.0) { fraction = 1.0; }

        // Background ring (dim grey)
        dc.setPenWidth(6);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, radius);

        // Filled progress arc — start at 12 o'clock (90 deg), go clockwise
        if (fraction > 0.0) {
            var startDeg = 90;
            var endDeg = startDeg - (360.0 * fraction).toNumber();
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, startDeg, endDeg);
        }
    }

    function colorForPhase(type) {
        if (type == Preset.PHASE_SQUEEZE) { return Graphics.COLOR_RED; }
        if (type == Preset.PHASE_RELAX)   { return Graphics.COLOR_GREEN; }
        if (type == Preset.PHASE_REST)    { return Graphics.COLOR_BLUE; }
        return Graphics.COLOR_WHITE; // READY
    }

    function labelForPhase(type) {
        var id;
        if (type == Preset.PHASE_SQUEEZE)    { id = Rez.Strings.PhaseSqueeze; }
        else if (type == Preset.PHASE_RELAX) { id = Rez.Strings.PhaseRelax; }
        else if (type == Preset.PHASE_REST)  { id = Rez.Strings.PhaseRest; }
        else                                  { id = Rez.Strings.PhaseReady; }
        return WatchUi.loadResource(id);
    }
}
