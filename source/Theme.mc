import Toybox.Lang;

// Colours of one colour scheme.
class Theme {
    var bg = 0x000000;
    var text = 0xFFFFFF;
    var dim = 0x9A9A9A;
    var dimmer = 0x6F6F6F;
    var panel = 0x1B1B1B;
    var border = 0x4A4A4A;
    var track = 0x3A3A3A;
    var inRange = 0x3DDC84;
    var outRange = 0xFF6A4D;

    function initialize(id) {
        if (id == Settings.THEME_LIGHT) {
            bg = 0xFFFFFF; text = 0x000000; dim = 0x333333; dimmer = 0x555555;
            panel = 0xEEEEEE; border = 0x000000; track = 0xBBBBBB;
            inRange = 0x008A3E; outRange = 0xD50000;
        } else if (id == Settings.THEME_CONTRAST || id == Settings.THEME_BLUE_ORANGE) {
            text = 0xFFFFFF; dim = 0xDDDDDD; dimmer = 0xBBBBBB;
            panel = 0x000000; border = 0xFFFFFF; track = 0x666666;
            // Blue/orange instead of green/red for red-green colour blindness.
            inRange = id == Settings.THEME_BLUE_ORANGE ? 0x4FC3F7 : 0x00FF66;
            outRange = id == Settings.THEME_BLUE_ORANGE ? 0xFFA000 : 0xFF3B30;
        }
    }
}
