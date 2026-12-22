import Toybox.Lang;
import Toybox.Test;

module JudgeTest {

    function step(kind, low, high, single) {
        var d = new StepData();
        d.kind = kind;
        d.low = low;
        d.high = high;
        d.single = single;
        return d;
    }

    function speed(secPerKm) {
        return 1000.0 / secPerKm;
    }

    (:test)
    function singlePaceTolerance(logger as Logger) as Boolean {
        var s = step(K_PACE, speed(207), speed(207), true);
        return Judge.rate(s, speed(207)) == DIR_NONE
            && Judge.rate(s, speed(209)) == DIR_NONE
            && Judge.rate(s, speed(211)) == DIR_UP
            && Judge.rate(s, speed(203)) == DIR_DOWN;
    }

    (:test)
    function paceRangeIsStrict(logger as Logger) as Boolean {
        // 4:28-5:14 /km
        var s = step(K_PACE, speed(314), speed(268), false);
        return Judge.rate(s, speed(300)) == DIR_NONE
            && Judge.rate(s, speed(316)) == DIR_UP
            && Judge.rate(s, speed(266)) == DIR_DOWN;
    }

    (:test)
    function hrSingleTolerance(logger as Logger) as Boolean {
        var s = step(K_HR, 150, 150, true);
        return Judge.rate(s, 152) == DIR_NONE && Judge.rate(s, 153) == DIR_DOWN && Judge.rate(s, 147) == DIR_UP;
    }

    (:test)
    function powerRange(logger as Logger) as Boolean {
        var s = step(K_POWER, 250, 280, false);
        return Judge.rate(s, 265) == DIR_NONE && Judge.rate(s, 240) == DIR_UP && Judge.rate(s, 290) == DIR_DOWN;
    }

    (:test)
    function noTargetOrValue(logger as Logger) as Boolean {
        return Judge.rate(step(K_NONE, null, null, false), 3.0) == null
            && Judge.rate(step(K_HR, 140, 150, false), null) == null
            && Judge.rate(null, 3.0) == null;
    }

    (:test)
    function standingStillNeedsMore(logger as Logger) as Boolean {
        return Judge.rate(step(K_PACE, speed(300), speed(280), false), 0.0) == DIR_UP;
    }
}
