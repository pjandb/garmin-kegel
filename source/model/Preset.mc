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
        var type;     // one of PHASE_*
        var duration; // seconds

        function initialize(t, d) {
            type = t;
            duration = d;
        }
    }

    class PresetDef {
        var nameId; // resource id (Rez.Strings.*)
        var phases; // Array of Phase

        function initialize(n, p) {
            nameId = n;
            phases = p;
        }

        function totalDuration() {
            var sum = 0;
            for (var i = 0; i < phases.size(); i++) {
                sum += phases[i].duration;
            }
            return sum;
        }
    }

    function appendSlowReps(phases, holdSec, restSec, reps) {
        for (var i = 0; i < reps; i++) {
            phases.add(new Phase(PHASE_SQUEEZE, holdSec));
            phases.add(new Phase(PHASE_RELAX, restSec));
        }
    }

    function appendFastReps(phases, reps) {
        for (var i = 0; i < reps; i++) {
            phases.add(new Phase(PHASE_SQUEEZE, 1));
            phases.add(new Phase(PHASE_RELAX, 1));
        }
    }

    function readyPhase() {
        return new Phase(PHASE_READY, 3);
    }

    // Beginner: 3s hold / 6s rest x 10 + fast 1s/1s x 10  (~2 min)
    function beginner() {
        var p = [];
        p.add(readyPhase());
        appendSlowReps(p, 3, 6, 10);
        p.add(new Phase(PHASE_REST, 15));
        appendFastReps(p, 10);
        return new PresetDef(Rez.Strings.PresetBeginner, p);
    }

    // Intermediate: 6s/6s x 10 (2 sets, 30s break) + fast 1s/1s x 10  (~5 min)
    function intermediate() {
        var p = [];
        p.add(readyPhase());
        appendSlowReps(p, 6, 6, 10);
        p.add(new Phase(PHASE_REST, 30));
        appendSlowReps(p, 6, 6, 10);
        p.add(new Phase(PHASE_REST, 30));
        appendFastReps(p, 10);
        return new PresetDef(Rez.Strings.PresetIntermediate, p);
    }

    // Advanced: 10s/10s x 10 (3 sets, 30s break) + fast 1s/1s x 15  (~11 min)
    function advanced() {
        var p = [];
        p.add(readyPhase());
        for (var s = 0; s < 3; s++) {
            appendSlowReps(p, 10, 10, 10);
            p.add(new Phase(PHASE_REST, 30));
        }
        appendFastReps(p, 15);
        return new PresetDef(Rez.Strings.PresetAdvanced, p);
    }

    function all() {
        return [ beginner(), intermediate(), advanced() ];
    }
}
