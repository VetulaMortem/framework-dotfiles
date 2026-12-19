//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import ".."

PanelWindow {
    id: mediaEdgeWindow

    anchors {
        bottom: true
    }
    margins.bottom: -3

    // Breite passt gut zu 3 Buttons; Höhe = Pill-Höhe
    implicitWidth: 180
    implicitHeight: 40
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-media-hotedge"

    // Aktiven Player suchen (bevorzugt einen, der gerade abspielt)
    readonly property var activePlayer: {
        const players = Mpris.players.values
        if (!players || players.length === 0)
            return null

        for (let i = 0; i < players.length; i++) {
            if (players[i].playbackState === MprisPlaybackState.Playing)
                return players[i]
        }
        return players[0]
    }

    // Fenster nur aktivieren, wenn ein Player da ist
    visible: activePlayer !== null

    property bool revealed: false

    Timer {
        id: hideTimer
        interval: 250
        repeat: false
        onTriggered: {
            if (!hoverHandler.hovered) {
                mediaEdgeWindow.revealed = false
            }
        }
    }

    // Eingabemaske: im eingeklappten Zustand nur ein 6px hoher Streifen unten,
    // ausgeklappt die gesamte Pill
    mask: Region {
        item: mediaEdgeWindow.revealed ? contentBox : triggerStrip
    }

    // Unsichtbarer Hot-Edge-Streifen am unteren Bildschirmrand
    Item {
        id: triggerStrip
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 6
    }

    HoverHandler {
        id: hoverHandler
        onHoveredChanged: {
            if (hovered) {
                hideTimer.stop()
                mediaEdgeWindow.revealed = true
            } else {
                hideTimer.restart()
            }
        }
    }

    Rectangle {
        id: contentBox
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height
        y: mediaEdgeWindow.revealed ? 0 : parent.height

        color: Theme.background
        border.color: Theme.border
        border.width: Theme.width
        bottomLeftRadius: 0
        bottomRightRadius: 0
        topLeftRadius: 32
        topRightRadius: 32

        Behavior on y {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 22

            // Previous / Backward
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 20
                color: prevArea.containsMouse ? Theme.accent : Theme.text
                opacity: (mediaEdgeWindow.activePlayer && mediaEdgeWindow.activePlayer.canGoPrevious) ? 1.0 : 0.4
                text: "󰒮"

                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: mediaEdgeWindow.activePlayer !== null && mediaEdgeWindow.activePlayer.canGoPrevious
                    onClicked: mediaEdgeWindow.activePlayer.previous()
                }
            }

            // Play / Pause
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 22
                color: playArea.containsMouse ? Theme.accent : Theme.text
                text: (mediaEdgeWindow.activePlayer && mediaEdgeWindow.activePlayer.playbackState === MprisPlaybackState.Playing)
                      ? "󰏤"
                      : "󰐊"

                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: mediaEdgeWindow.activePlayer !== null && mediaEdgeWindow.activePlayer.canTogglePlaying
                    onClicked: mediaEdgeWindow.activePlayer.togglePlaying()
                }
            }

            // Next / Forward
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 20
                color: nextArea.containsMouse ? Theme.accent : Theme.text
                opacity: (mediaEdgeWindow.activePlayer && mediaEdgeWindow.activePlayer.canGoNext) ? 1.0 : 0.4
                text: "󰒭"

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: mediaEdgeWindow.activePlayer !== null && mediaEdgeWindow.activePlayer.canGoNext
                    onClicked: mediaEdgeWindow.activePlayer.next()
                }
            }
        }
    }
}
