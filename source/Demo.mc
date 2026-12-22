import Toybox.Activity;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Fixed "step 6 too slow" state for simulator screenshots (build.sh demo).
// DEMO_THEME / DEMO_SIZE come from DemoConfig.mc; -1 cycles through all every 4 s.
(:demo)
module Demo {

    function enabled() {
        return true;
    }

    function look() {
        var t = System.getTimer() / 4000;
        return [DEMO_THEME >= 0 ? DEMO_THEME : t % 4, DEMO_SIZE >= 0 ? DEMO_SIZE : (t / 4) % 3];
    }

    function fill(view) {
        var hard = WatchUi.loadResource(Rez.Strings.DemoHard);
        var jog = WatchUi.loadResource(Rez.Strings.DemoJog);

        var cur = new StepData();
        cur.name = hard;
        cur.kind = K_PACE;
        cur.low = 1000.0 / 207;
        cur.high = cur.low;
        cur.single = true;
        cur.durType = Activity.WORKOUT_STEP_DURATION_TIME;
        cur.durValue = 120;

        var prev = new StepData();
        prev.name = jog;
        prev.durType = Activity.WORKOUT_STEP_DURATION_TIME;
        prev.durValue = 90;
        prev.avgText = "4:55";
        prev.avgColor = view.inColor();

        var next = new StepData();
        next.name = jog;
        next.kind = K_PACE;
        next.low = 1000.0 / 314;
        next.high = 1000.0 / 268;
        next.durType = Activity.WORKOUT_STEP_DURATION_TIME;
        next.durValue = 60;

        view.setDemoState(cur, prev, next, 72000, 72.0 / 213.0 * 1000.0, 1000.0 / 216, 168);
    }
}

(:nodemo)
module Demo {

    function enabled() {
        return false;
    }

    function look() {
        return null;
    }

    function fill(view) {
    }
}
