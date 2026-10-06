using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.Graphics;

//
// Static "about" screen showing app name and a two-line tagline. Lines are
// spaced by font height so they do not depend on the screen resolution.
//
class AboutView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var cx = dc.getWidth() / 2;
        var titleH = dc.getFontHeight(Graphics.FONT_LARGE);
        var lineH = dc.getFontHeight(Graphics.FONT_TINY);
        var y = (dc.getHeight() - titleH - 2 * lineH) / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.drawText(
            cx,
            y,
            Graphics.FONT_LARGE,
            WatchUi.loadResource(Rez.Strings.AppName) as Lang.String,
            Graphics.TEXT_JUSTIFY_CENTER
        );
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            cx,
            y + titleH,
            Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.AboutTagline1) as Lang.String,
            Graphics.TEXT_JUSTIFY_CENTER
        );
        dc.drawText(
            cx,
            y + titleH + lineH,
            Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.AboutTagline2) as Lang.String,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }
}

class AboutDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Lang.Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
