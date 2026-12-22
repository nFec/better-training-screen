import Toybox.Lang;

// Rates a value against a step target.
module Judge {

    // Returns DIR_NONE (on target), DIR_UP (more speed or effort needed), DIR_DOWN,
    // or null when the step has no target or there is no value.
    // Ranges count exactly; single values get the TOL_* tolerance. The extra 0.5
    // matches display rounding (whole seconds, bpm, watts).
    function rate(step, v) {
        if (step == null || step.kind == K_NONE || v == null) {
            return null;
        }
        if (step.kind == K_PACE) {
            if (v < 0.3) {
                return DIR_UP;
            }
            var p = 1000.0 / v;
            var pSlow = 1000.0 / step.low;
            var pFast = 1000.0 / step.high;
            if (step.single) {
                var c = (pSlow + pFast) / 2.0;
                pSlow = c + TOL_PACE_S;
                pFast = c - TOL_PACE_S;
            }
            if (p > pSlow + 0.5) { return DIR_UP; }
            if (p < pFast - 0.5) { return DIR_DOWN; }
            return DIR_NONE;
        }
        var lo = step.low.toFloat();
        var hi = step.high.toFloat();
        if (step.single) {
            var tol = step.kind == K_HR ? TOL_HR : lo * TOL_POWER_PCT;
            lo = lo - tol;
            hi = hi + tol;
        }
        if (v < lo - 0.5) { return DIR_UP; }
        if (v > hi + 0.5) { return DIR_DOWN; }
        return DIR_NONE;
    }
}
