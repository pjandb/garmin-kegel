using Toybox.Lang;

//
// Preset definitions and phase-sequence builder.
//
// All presets follow standard PFMT structure (slow endurance contractions
// followed by fast power contractions), aligned with ICS / Bo recommendations.
// Rest duration is always >= hold duration to avoid fatigue / muscle
// substitution. Hard-coded values keep the MVP simple; a custom builder
// can be added later.
//
module Preset {

    enum {
        PHASE_READY   = 0, // pre-workout countdown, no vibration
        PHASE_SQUEEZE = 1, // contract pelvic floor
        PHASE_RELAX   = 2, // release between reps
        PHASE_REST    = 3, // longer break between sets
        PHASE_DONE    = 4  // sentinel, engine fires completion vibe
    }

    class Phase {
        var type as Lang.Number;     // one of PHASE_*
        var duration as Lang.Number; // seconds

        function initialize(t as Lang.Number, d as Lang.Number) {
            type = t;
            duration = d;
        }
    }

    class PresetDef {
        var nameId as Lang.ResourceId; // Rez.Strings.*
        var phases as Lang.Array<Phase>;

        function initialize(n as Lang.ResourceId, p as Lang.Array<Phase>) {
            nameId = n;
            phases = p;
        }

        function totalDuration() as Lang.Number {
            var sum = 0;
            for (var i = 0; i < phases.size(); i++) {
                sum += phases[i].duration;
            }
            return sum;
        }
    }

    function appendSlowReps(phases as Lang.Array<Phase>, holdSec as Lang.Number, restSec as Lang.Number, reps as Lang.Number) as Void {
        for (var i = 0; i < reps; i++) {
            phases.add(new Phase(PHASE_SQUEEZE, holdSec));
            phases.add(new Phase(PHASE_RELAX, restSec));
        }
    }

    function appendFastReps(phases as Lang.Array<Phase>, reps as Lang.Number) as Void {
        for (var i = 0; i < reps; i++) {
            phases.add(new Phase(PHASE_SQUEEZE, 1));
            phases.add(new Phase(PHASE_RELAX, 1));
        }
    }

    function readyPhase() as Phase {
        return new Phase(PHASE_READY, 3);
    }

    // Beginner: 3s hold / 6s rest x 10, 15s break, fast 1s/1s x 10  (128 s, ~2 min)
    function beginner() as PresetDef {
        var p = [] as Lang.Array<Phase>;
        p.add(readyPhase());
        appendSlowReps(p, 3, 6, 10);
        p.add(new Phase(PHASE_REST, 15));
        appendFastReps(p, 10);
        return new PresetDef(Rez.Strings.PresetBeginner, p);
    }

    // Intermediate: 6s/6s x 10 (2 sets, 30s break after each) + fast 1s/1s x 10  (323 s, ~5 min)
    function intermediate() as PresetDef {
        var p = [] as Lang.Array<Phase>;
        p.add(readyPhase());
        appendSlowReps(p, 6, 6, 10);
        p.add(new Phase(PHASE_REST, 30));
        appendSlowReps(p, 6, 6, 10);
        p.add(new Phase(PHASE_REST, 30));
        appendFastReps(p, 10);
        return new PresetDef(Rez.Strings.PresetIntermediate, p);
    }

    // Advanced: 10s/10s x 10 (3 sets, 30s break after each) + fast 1s/1s x 15  (723 s, ~12 min)
    function advanced() as PresetDef {
        var p = [] as Lang.Array<Phase>;
        p.add(readyPhase());
        for (var s = 0; s < 3; s++) {
            appendSlowReps(p, 10, 10, 10);
            p.add(new Phase(PHASE_REST, 30));
        }
        appendFastReps(p, 15);
        return new PresetDef(Rez.Strings.PresetAdvanced, p);
    }

    function all() as Lang.Array<PresetDef> {
        return [ beginner(), intermediate(), advanced() ];
    }
}
