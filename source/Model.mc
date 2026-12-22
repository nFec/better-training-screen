import Toybox.Lang;

// Step average stays neutral (white) for the first 10 s of a step.
const GRACE_MS = 10000;
// Colour of the live value comes from the mean of the last 10 samples (compute runs at 1 Hz).
const SMOOTH_N = 10;
// Tolerance for single-value targets: pace +-2 s/km, heart rate +-2 bpm, power +-2 %.
const TOL_PACE_S = 2.0;
const TOL_HR = 2.0;
const TOL_POWER_PCT = 0.02;
// Power samples kept for the live average (max selectable window).
const POWER_BUF_N = 10;

// Target kind of a step.
enum {
    K_NONE,
    K_PACE,
    K_HR,
    K_POWER
}

// Verdict of a value against a target: in range, needs more effort, needs less effort.
enum {
    DIR_NONE,
    DIR_UP,
    DIR_DOWN
}

// A decoded workout step. Targets are normalised:
// pace as speed in m/s (low = slower), heart rate in bpm, power in watts.
class StepData {
    var name = "";
    var kind = K_NONE;
    var low = null;
    var high = null;
    var single = false;
    var durType = null;
    var durValue = null;
    // Set when the step is completed, for the PREV line.
    var avgText = null;
    var avgColor = 0xFFFFFF;

    function initialize() {
    }
}
