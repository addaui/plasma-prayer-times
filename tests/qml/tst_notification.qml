import QtQuick
import QtTest
import org.kde.notification
import "../../package/contents/ui/code/Notifications.js" as Notifications

TestCase {
    name: "NotificationSmoke"

    function test_notificationTypeIsAvailable() {
        // Compile/create the same kind of KNotification object used by main.qml,
        // without calling sendEvent() so running tests never disturbs the desktop.
        var component = Qt.createQmlObject(
            'import QtQuick; import org.kde.notification; Notification { componentName: "plasma_workspace"; eventId: "notification"; iconName: "preferences-system-time"; autoDelete: true }',
            this, "notificationSmoke");
        verify(component !== null, "Notification object created");
        compare(typeof component.sendEvent, "function");
        compare(component.componentName, "plasma_workspace");
        compare(component.eventId, "notification");
        component.title = "Prayer Times test";
        component.text = "Notification smoke test";
        compare(component.title, "Prayer Times test");
        component.destroy();
    }

    function test_eventKeysDistinguishKindsAndDays() {
        var at = Notifications.eventKey({ kind: "at", id: "asr", dateKey: "2026-12-23" });
        var pre = Notifications.eventKey({ kind: "pre", id: "asr", dateKey: "2026-12-23", preMinutes: 10 });
        var nextDay = Notifications.eventKey({ kind: "at", id: "asr", dateKey: "2026-12-24" });
        compare(at, "at:asr:2026-12-23:at");
        compare(pre, "pre:asr:2026-12-23:10");
        verify(at !== pre && at !== nextDay && pre !== nextDay);
        compare(Notifications.eventKey(null), "");
    }
}
