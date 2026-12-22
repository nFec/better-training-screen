import Toybox.Application;
import Toybox.Lang;

// User settings (Connect IQ app). Property keys carry a version suffix: the watch keeps
// stored values of existing keys across updates, so a changed default needs a new key.
module Settings {

    const THEME_STANDARD = 0;
    const THEME_CONTRAST = 1;
    const THEME_LIGHT = 2;
    const THEME_BLUE_ORANGE = 3;

    const SIZE_FACTORS = [1.0, 1.15, 1.3];

    const DEF_THEME = THEME_STANDARD;
    const DEF_SIZE = 1;
    const DEF_POWER_AVG_S = 5;

    function theme() {
        var t = read("themeV3", DEF_THEME);
        return (t < 0 || t > 3) ? DEF_THEME : t;
    }

    function size() {
        var s = read("fontSizeV3", DEF_SIZE);
        return (s < 0 || s > 2) ? DEF_SIZE : s;
    }

    function powerAvgS() {
        var s = read("powerAvgS", DEF_POWER_AVG_S);
        return (s < 1 || s > POWER_BUF_N) ? DEF_POWER_AVG_S : s;
    }

    function exactDetect() {
        return read("tpSingle", true) != false;
    }

    function ftp() {
        return read("ftp", 0);
    }

    // A key missing from the stored settings falls back to the build default, not 0.
    function read(key, def) {
        var v = null;
        try {
            v = Application.Properties.getValue(key);
        } catch (e) {
            v = null;
        }
        return v != null ? v : def;
    }
}
