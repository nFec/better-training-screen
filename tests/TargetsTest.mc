import Toybox.Activity;
import Toybox.Lang;
import Toybox.Test;

// Raw values below are taken from real watch logs (TrainingPeaks plans on a FR965).
module TargetsTest {

    function pace(lo, hi, exact) {
        var d = new StepData();
        Targets.applyTarget(d, Activity.WORKOUT_STEP_TARGET_SPEED, lo, hi, null, 0, exact);
        return d;
    }

    function near(a, b) {
        var x = a - b;
        return x < 0.001 && x > -0.001;
    }

    (:test)
    function exportedSingleCollapses(logger as Logger) as Boolean {
        // 3:27 /km exported as +-5 %: 4.589..5.072 m/s
        var mid = 1000.0 / 207;
        var d = pace(mid * 0.95, mid * 1.05, true);
        return d.kind == K_PACE && d.single && near(d.low, mid) && near(d.high, mid);
    }

    (:test)
    function exportedSingleKeptWhenOff(logger as Logger) as Boolean {
        var mid = 1000.0 / 207;
        var d = pace(mid * 0.95, mid * 1.05, false);
        return !d.single && d.high > d.low;
    }

    (:test)
    function realRangeNotCollapsed(logger as Logger) as Boolean {
        // 75-83 % threshold pace range, ratio 1.1067
        var d = pace(3.0, 3.0 * 1.1067, true);
        return !d.single;
    }

    (:test)
    function paceInMmPerSecond(logger as Logger) as Boolean {
        var d = pace(3500, 4000, true);
        return near(d.low, 3.5) && near(d.high, 4.0);
    }

    (:test)
    function hrBpmEncoding(logger as Logger) as Boolean {
        // lo=223 hi=241 seen in the log: 123-141 bpm
        var d = new StepData();
        Targets.applyTarget(d, Activity.WORKOUT_STEP_TARGET_HEART_RATE, 223, 241, null, 0, true);
        return d.kind == K_HR && d.low == 123 && d.high == 141;
    }

    (:test)
    function hrZoneNumber(logger as Logger) as Boolean {
        var d = new StepData();
        Targets.applyTarget(d, Activity.WORKOUT_STEP_TARGET_HEART_RATE, 2, 0, [100, 120, 140, 160, 175, 190], 0, true);
        return d.low == 120 && d.high == 140;
    }

    (:test)
    function hrPercentWithoutZonesIsOpen(logger as Logger) as Boolean {
        var d = new StepData();
        Targets.applyTarget(d, Activity.WORKOUT_STEP_TARGET_HEART_RATE, 80, 90, null, 0, true);
        return d.kind == K_NONE;
    }

    (:test)
    function powerWattsAndPercent(logger as Logger) as Boolean {
        var w = new StepData();
        Targets.applyTarget(w, Activity.WORKOUT_STEP_TARGET_POWER, 1250, 1280, null, 0, true);
        var p = new StepData();
        Targets.applyTarget(p, Activity.WORKOUT_STEP_TARGET_POWER, 90, 100, null, 300, true);
        var none = new StepData();
        Targets.applyTarget(none, Activity.WORKOUT_STEP_TARGET_POWER, 90, 100, null, 0, true);
        return w.low == 250 && w.high == 280 && p.low == 270 && p.high == 300 && none.kind == K_NONE;
    }

    (:test)
    function stepNamePrefersNameThenNotes(logger as Logger) as Boolean {
        return Targets.stepName("", "Laufen - Hart") .equals("Laufen - Hart")
            && Targets.stepName("A", "B").equals("A")
            && Targets.stepName(null, "") == null
            && Targets.stepName("0123456789abcdefghij", null).length() == Targets.NAME_MAX;
    }
}
