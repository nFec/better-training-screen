import Toybox.Activity;
import Toybox.Lang;
import Toybox.System;

// Raw workout step fields, written to GARMIN/Apps/LOGS/<app>.TXT when that file exists on
// the watch. Only in the sideload build (monkey.jungle); the store build excludes :log.
(:log)
module DebugLog {

    var lastLine = "";

    function enabled() {
        return true;
    }

    function step(si) {
        var line = "CUR " + stepInfoText(si);
        if (Activity has :getNextWorkoutStep) {
            line += " || NEXT " + stepInfoText(Activity.getNextWorkoutStep());
        }
        if (!line.equals(lastLine)) {
            if (lastLine.length() == 0) {
                System.println("PROFILE " + profileText());
            }
            System.println(line);
            lastLine = line;
        }
    }

    function profileText() {
        if (!(Activity has :getProfileInfo)) {
            return "n/a";
        }
        var p = Activity.getProfileInfo();
        return "name=" + p.name + "|sport=" + p.sport + "|subSport=" + p.subSport
            + "|uid=" + p.uniqueIdentifier;
    }

    function stepInfoText(si) {
        if (si == null) {
            return "null";
        }
        var t = "name=" + si.name + "|notes=" + si.notes + "|int=" + si.intensity
            + "|sport=" + si.sport + "|subSport=" + si.subSport;
        var st = si.step;
        if (st instanceof Activity.WorkoutIntervalStep) {
            t += "|rep=" + st.repetitionNumber + "|active{" + stepText(st.activeStep)
                + "}|rest{" + stepText(st.restStep) + "}";
        } else {
            t += "|step{" + stepText(st) + "}";
        }
        return t;
    }

    function stepText(st) {
        if (st == null) {
            return "null";
        }
        return "dt=" + st.durationType + "|dv=" + st.durationValue + "|tt=" + st.targetType
            + "|lo=" + st.targetValueLow + "|hi=" + st.targetValueHigh;
    }
}

(:nolog)
module DebugLog {

    function enabled() {
        return false;
    }

    function step(si) {
    }
}
