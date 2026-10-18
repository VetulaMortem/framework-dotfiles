pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io // Falls Quickshell FileIO o.ä. bietet, oder Standard QML

QtObject {
    id: root

    property bool doNotDisturb: false
    property bool idleInhibited: false
    property bool crossHair: false
    property bool notificationCenterOpen: false
    property bool isLocked: false
    property int messageCount: 0
    property list<QtObject> newMessages
    property list<QtObject> centerMessages

    // Pfad zur Speicherdatei (z.B. im Cache- oder Config-Verzeichnis von Quickshell)
    readonly property string saveFilePath: "/home/vetula/.config/quickshell/" + "/state_store.json"

    // Timer, um Schreibvorgänge zu bündeln (Debouncing), falls sich Werte schnell ändern
    property Timer saveTimer: Timer {
        interval: 200
        running: false
        repeat: false
        onTriggered: root.saveState()
    }

    Component.onCompleted: {
        loadState();
    }

    // Werte überwachen und bei Änderung Timer starten
    onDoNotDisturbChanged: saveTimer.restart()
    onIdleInhibitedChanged: saveTimer.restart()
    onCrossHairChanged: saveTimer.restart()
    onNotificationCenterOpenChanged: saveTimer.restart()
    onMessageCountChanged: saveTimer.restart()
    onIsLockedChanged: saveTimer.restart()

    function saveState() {
        var data = {
            "doNotDisturb": doNotDisturb,
            "idleInhibited": idleInhibited,
            "crossHair": crossHair,
            "notificationCenterOpen": notificationCenterOpen,
            "messageCount": messageCount,
            "isLocked": isLocked
        };
        var xhr = new XMLHttpRequest();
        // file:// URL für lokalen Dateizugriff
        var path = "file://" + saveFilePath;
        xhr.open("PUT", path, true);
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                // Optional: Fehlerbehandlung
            }
        };
        xhr.send(JSON.stringify(data));
    }

    function loadState() {
        var xhr = new XMLHttpRequest();
        var path = "file://" + saveFilePath;

        xhr.open("GET", path, false); // Synchron laden beim Start
        try {
            xhr.send(null);
            if (xhr.status === 200 || xhr.status === 0) {
                var data = JSON.parse(xhr.responseText);
                
                // Werte ohne Trigger-Schleife zu erzeugen setzen
                if (data.doNotDisturb !== undefined) doNotDisturb = data.doNotDisturb;
                if (data.idleInhibited !== undefined) idleInhibited = data.idleInhibited;
                if (data.crossHair !== undefined) crossHair = data.crossHair;
                if (data.notificationCenterOpen !== undefined) notificationCenterOpen = data.notificationCenterOpen;
                if (data.messageCount !== undefined) messageCount = data.messageCount;
                if (data.isLocked !== undefined) isLocked = data.isLocked;
                
                console.log("State erfolgreich geladen von:", saveFilePath);
            }
        } catch (e) {
            console.log("Kein vorheriger State gefunden oder Fehler beim Laden:", e);
        }
    }
}
