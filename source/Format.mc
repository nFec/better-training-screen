import Toybox.Activity;
import Toybox.Lang;

// Text formatting for times, pace, distances and targets. imperial = statute units
// (pace per mile, distances in miles) as set on the watch.
module Fmt {

    const M_PER_MI = 1609.344;

    // m:ss below one hour, h:mm:ss from one hour.
    function mmss(sec) {
        if (sec == null) {
            return "--:--";
        }
        var s = (sec + 0.5).toNumber();
        if (s < 0) { s = 0; }
        if (s >= 3600) {
            return (s / 3600).format("%d") + ":" + (s / 60 % 60).format("%02d") + ":" + (s % 60).format("%02d");
        }
        return (s / 60).format("%d") + ":" + (s % 60).format("%02d");
    }

    // 12 h clock without am/pm, as on the watch faces.
    function clock(hour, min, is24) {
        if (is24) {
            return hour.format("%02d") + ":" + min.format("%02d");
        }
        var h = hour % 12;
        return (h == 0 ? 12 : h).format("%d") + ":" + min.format("%02d");
    }

    // speed in m/s.
    function paceText(speed, imperial) {
        if (speed == null || speed < 0.3) {
            return "--:--";
        }
        var sec = (imperial ? M_PER_MI : 1000.0) / speed;
        if (sec > 5999) {
            return "--:--";
        }
        return mmss(sec);
    }

    // Step length for the PREV/NEXT lines.
    function distText(m, imperial) {
        if (imperial) {
            return (m / M_PER_MI).format("%.2f") + " mi";
        }
        if (m >= 1000) {
            return (m / 1000.0).format("%.2f") + " km";
        }
        return (m + 0.5).toNumber().format("%d") + " m";
    }

    // Remaining distance in the step box: [value, unit] with unit "km", "m" or "mi".
    function remaining(m, imperial) {
        if (m < 0) { m = 0; }
        if (imperial) {
            return [(m / M_PER_MI).format("%.2f"), "mi"];
        }
        if (m >= 1000) {
            return [(m / 1000.0).format("%.2f"), "km"];
        }
        return [(m + 0.5).toNumber().format("%d"), "m"];
    }

    function value(kind, v, imperial) {
        if (v == null) {
            return kind == K_PACE || kind == K_NONE ? "--:--" : "--";
        }
        if (kind == K_HR || kind == K_POWER) {
            return (v + 0.5).toNumber().format("%d");
        }
        return paceText(v, imperial);
    }

    // openLabel: text for a step without target.
    function goal(step, openLabel, imperial) {
        if (step == null || step.kind == K_NONE) {
            return openLabel;
        }
        if (step.kind == K_PACE) {
            if (step.single) {
                return paceText((step.low + step.high) / 2.0, imperial);
            }
            return paceText(step.high, imperial) + "-" + paceText(step.low, imperial);
        }
        var unit = step.kind == K_POWER ? " W" : "";
        if (step.single) {
            return step.low.format("%d") + unit;
        }
        return step.low.format("%d") + "-" + step.high.format("%d") + unit;
    }

    function duration(step, imperial) {
        if (step == null || step.durValue == null) {
            return "";
        }
        if (step.durType == Activity.WORKOUT_STEP_DURATION_TIME) {
            return mmss(step.durValue);
        }
        if (step.durType == Activity.WORKOUT_STEP_DURATION_DISTANCE) {
            return distText(step.durValue, imperial);
        }
        return "";
    }
}
