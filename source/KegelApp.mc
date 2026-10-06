using Toybox.Application;
using Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

(:background)
class KegelApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Lang.Dictionary?) as Void {
    }

    function onStop(state as Lang.Dictionary?) as Void {
    }

    (:typecheck(disableBackgroundCheck))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        // Re-register on every launch; it is cheap and restores a
        // registration lost to a reinstall.
        ReminderScheduler.reschedule();
        return [ new MainMenuView(), new MainMenuDelegate() ];
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [ new ReminderService() ];
    }
}
