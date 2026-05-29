using Toybox.Application;
using Toybox.WatchUi;

class KegelApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        return [ new MainMenuView(), new MainMenuDelegate() ];
    }
}
