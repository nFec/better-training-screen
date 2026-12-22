import Toybox.Activity;
import Toybox.Lang;

// Turns raw Connect IQ workout steps into StepData. No device or settings access:
// everything it needs is passed in, so it can be unit tested.
module Targets {

    // FIT target types not covered by named Activity constants on all devices.
    const T_SPEED_LAP = 12;
    const T_HR_LAP = 13;
    const T_POWER_3S = 7;
    const T_POWER_LAP = 10;

    // A single target exported as a +-5 % speed range has high/low = 1.05/0.95 = 1.1053.
    // A real 75-83 % range is 1.1067, so the window has to stay this narrow.
    const EXACT_RATIO_MIN = 1.1035;
    const EXACT_RATIO_MAX = 1.1062;

    const NAME_MAX = 18;

    // si: Activity.WorkoutStepInfo or null. zones: UserProfile heart rate zones or null.
    // ftp: watts or 0. exactDetect: collapse +-5 % pace ranges. Returns StepData or null;
    // name is null when the step has none, the caller supplies a fallback.
    function decode(si, zones, ftp, exactDetect) {
        if (si == null) {
            return null;
        }
        var d = new StepData();
        d.name = stepName(si.name, si.notes);
        var st = si.step;
        if (st instanceof Activity.WorkoutIntervalStep) {
            st = (si.intensity == Activity.WORKOUT_INTENSITY_REST) ? st.restStep : st.activeStep;
        }
        if (st == null) {
            return d;
        }
        d.durType = st.durationType;
        d.durValue = st.durationValue;
        applyTarget(d, st.targetType, st.targetValueLow, st.targetValueHigh, zones, ftp, exactDetect);
        return d;
    }

    // Garmin delivers the plan's step name in notes; name is usually empty.
    function stepName(name, notes) {
        var n = name;
        if (n == null || n.length() == 0) {
            n = notes;
        }
        if (n == null || n.length() == 0) {
            return null;
        }
        return n.length() > NAME_MAX ? n.substring(0, NAME_MAX) : n;
    }

    function applyTarget(d, t, lo, hi, zones, ftp, exactDetect) {
        if (lo == null || hi == null) {
            return;
        }
        if (t == Activity.WORKOUT_STEP_TARGET_SPEED || t == T_SPEED_LAP) {
            speedTarget(d, lo.toFloat(), hi.toFloat(), exactDetect);
        } else if (t == Activity.WORKOUT_STEP_TARGET_HEART_RATE || t == T_HR_LAP) {
            hrTarget(d, lo, hi, zones);
        } else if (t == Activity.WORKOUT_STEP_TARGET_POWER || (t >= T_POWER_3S && t <= T_POWER_LAP)) {
            powerTarget(d, lo, hi, ftp);
        }
    }

    function speedTarget(d, a, b, exactDetect) {
        // m/s; some sources send mm/s.
        if (a > 100.0 || b > 100.0) {
            a = a / 1000.0;
            b = b / 1000.0;
        }
        if (a <= 0.0 && b <= 0.0) {
            return;
        }
        if (a <= 0.0) { a = b; }
        if (b <= 0.0) { b = a; }
        d.kind = K_PACE;
        d.low = a < b ? a : b;
        d.high = a < b ? b : a;
        d.single = (1000.0 / d.low - 1000.0 / d.high) < 1.0;
        if (exactDetect && !d.single && isExportedSingle(d.low, d.high)) {
            var mid = (d.low + d.high) / 2.0;
            d.low = mid;
            d.high = mid;
            d.single = true;
        }
    }

    function isExportedSingle(low, high) {
        var ratio = high / low;
        return ratio > EXACT_RATIO_MIN && ratio < EXACT_RATIO_MAX;
    }

    // zones: [zone1 min, zone2 min, ..., zone5 min, max HR].
    function hrTarget(d, lo, hi, zones as Array<Number>?) {
        var hasZones = zones != null && zones.size() > 5;
        var a = null;
        var b = null;
        if (hi == 0 && lo >= 1 && lo <= 5 && hasZones) {
            a = zones[lo - 1];
            b = zones[lo];
        } else {
            var maxHr = hasZones ? zones[5] : null;
            a = hrValue(lo, maxHr);
            b = hrValue(hi, maxHr);
        }
        if (a == null || b == null) {
            return;
        }
        d.kind = K_HR;
        d.low = a < b ? a : b;
        d.high = a < b ? b : a;
        d.single = (d.high - d.low) < 1;
    }

    function powerTarget(d, lo, hi, ftp) {
        var a = powerValue(lo, ftp);
        var b = powerValue(hi, ftp);
        if (a == null || b == null || (a <= 0 && b <= 0)) {
            return;
        }
        d.kind = K_POWER;
        d.low = a < b ? a : b;
        d.high = a < b ? b : a;
        d.single = (d.high - d.low) < 1;
    }

    // FIT encoding: 1-100 = % of max heart rate, above 100 = bpm + 100.
    function hrValue(v, maxHr) {
        if (v > 100) {
            return v - 100;
        }
        if (maxHr != null && v > 0) {
            return (v * maxHr / 100.0 + 0.5).toNumber();
        }
        return null;
    }

    // FIT encoding: up to 1000 = % of FTP, above 1000 = watts + 1000.
    function powerValue(v, ftp) {
        if (v > 1000) {
            return v - 1000;
        }
        if (ftp != null && ftp > 0 && v > 0) {
            return (v * ftp / 100.0 + 0.5).toNumber();
        }
        return null;
    }
}
