import Toybox.Lang;
import Toybox.Test;

module FmtTest {

    (:test)
    function mmss(logger as Logger) as Boolean {
        return Fmt.mmss(0).equals("0:00") && Fmt.mmss(59.6).equals("1:00") && Fmt.mmss(-3).equals("0:00")
            && Fmt.mmss(null).equals("--:--") && Fmt.mmss(3599).equals("59:59")
            && Fmt.mmss(4500).equals("1:15:00") && Fmt.mmss(3661).equals("1:01:01");
    }

    (:test)
    function clock(logger as Logger) as Boolean {
        return Fmt.clock(13, 7, true).equals("13:07") && Fmt.clock(13, 7, false).equals("1:07")
            && Fmt.clock(0, 5, false).equals("12:05") && Fmt.clock(12, 0, false).equals("12:00")
            && Fmt.clock(9, 30, true).equals("09:30");
    }

    (:test)
    function paceMetricAndImperial(logger as Logger) as Boolean {
        var s = 1000.0 / 300;
        return Fmt.paceText(s, false).equals("5:00") && Fmt.paceText(s, true).equals("8:03")
            && Fmt.paceText(0.1, false).equals("--:--");
    }

    (:test)
    function remaining(logger as Logger) as Boolean {
        var a = Fmt.remaining(1500, false);
        var b = Fmt.remaining(420.4, false);
        var c = Fmt.remaining(1609.344, true);
        return a[0].equals("1.50") && a[1].equals("km") && b[0].equals("420") && b[1].equals("m")
            && c[0].equals("1.00") && c[1].equals("mi");
    }

    (:test)
    function goal(logger as Logger) as Boolean {
        var d = new StepData();
        d.kind = K_PACE;
        d.low = 1000.0 / 314;
        d.high = 1000.0 / 268;
        var h = new StepData();
        h.kind = K_HR;
        h.low = 123;
        h.high = 141;
        return Fmt.goal(d, "open", false).equals("4:28-5:14") && Fmt.goal(h, "open", false).equals("123-141")
            && Fmt.goal(null, "open", false).equals("open");
    }
}
