using Toybox.Application;
using Toybox.Background;
using Toybox.Lang;
using Toybox.System;

//
// Background entry point. Runs when the temporal event registered by
// ReminderScheduler fires, i.e. when a reminder is due and the app is not
// open. Asks the system to show its "open app?" prompt, then registers the
// next reminder.
//
// A background process cannot vibrate or draw; the system prompt is the
// whole reminder.
//
(:background)
class ReminderService extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        if (Application has :loadResource) {
            Background.requestApplicationWake(Application.loadResource(Rez.Strings.ReminderPrompt) as Lang.String);
        } else {
            Background.requestApplicationWake("Time for Kegel exercises. Start a session?");
        }
        ReminderScheduler.reschedule();
        Background.exit(null);
    }
}
