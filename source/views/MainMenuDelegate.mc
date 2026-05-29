using Toybox.WatchUi;

class MainMenuDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() {
        return true;
    }

    function onBack() {
        return false;
    }
}
