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

    implicitWidth: 230
    implicitHeight: 74
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-media-hotedge"

    readonly property var players: Mpris.players.values ?? []
    readonly property int playerCount: players.length

    property int selectedIndex: 0
    property bool userPinnedSelection: false

    readonly property var activePlayer: {
        if (playerCount === 0)
            return null
        const idx = Math.max(0, Math.min(selectedIndex, playerCount - 1))
        return players[idx]
    }

    readonly property string activePlayerName: {
        const p = activePlayer
        if (!p)
            return ""
        return p.identity || p.dbusName || "Media"
    }

    function clampSelection() {
        if (playerCount === 0) {
            selectedIndex = 0
            userPinnedSelection = false
            return
        }
        if (selectedIndex >= playerCount) {
            selectedIndex = playerCount - 1
        }
        if (!userPinnedSelection) {
            for (let i = 0; i < playerCount; i++) {
                if (players[i].playbackState === MprisPlaybackState.Playing) {
                    selectedIndex = i
                    break
                }
            }
        }
    }

    function cyclePlayer(delta) {
        if (playerCount <= 1)
            return
        userPinnedSelection = true
        selectedIndex = (selectedIndex + delta + playerCount) % playerCount
    }

    onPlayerCountChanged: clampSelection()
    Component.onCompleted: clampSelection()

    visible: activePlayer !== null

    property bool revealed:false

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

    // Eingabemaske: eingeklappt nur der Hot-Edge-Streifen, ausgeklappt beide Pillen
	mask: Region {
    regions: [
        Region {
            item: mediaEdgeWindow.revealed ? controlsPill : triggerStrip
        },
        Region {
            item: mediaEdgeWindow.revealed ? playerPill : triggerStrip
        }
    ]
}
    // Unsichtbarer Hot-Edge-Streifen am unteren Rand
    Item {
        id: triggerStrip
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: 230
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

    // Obere kleinere Pill: zentrierte Mediensteuerung
    Rectangle {
        id: controlsPill
        width: 148
        height: 36
        anchors.horizontalCenter: parent.horizontalCenter
        y: mediaEdgeWindow.revealed ? 0 : mediaEdgeWindow.height + 10

        color: Theme.background
        border.color: Theme.border
        border.width: Theme.width
        radius: 18

        Behavior on y {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 22

            // Previous
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 19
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
                font.pixelSize: 21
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

            // Next
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 19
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

    // Untere Basis-Pill (230px): Player-Name + Hoch/Runter-Wechsler
    Rectangle {
        id: playerPill
        width: 230
        height: 40
        anchors.horizontalCenter: parent.horizontalCenter
        y: mediaEdgeWindow.revealed ? (parent.height - height) : parent.height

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

        Item {
            anchors.fill: parent
            anchors.leftMargin: 29
            anchors.rightMargin: 5

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: switcherColumn.visible ? switcherColumn.left : parent.right
                anchors.rightMargin: switcherColumn.visible ? 0 : 24
                horizontalAlignment: Text.AlignHCenter
                font.family: "JetBrainsMono NF"
                font.pixelSize: 13
                font.bold: true
                color: Theme.text
                text: mediaEdgeWindow.activePlayerName
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Column {
                id: switcherColumn
                width: 24
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                spacing: -4
                visible: mediaEdgeWindow.playerCount > 1

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.family: "JetBrainsMono NF"
                    font.pixelSize: 15
                    lineHeight: 0.85
                    color: upArea.containsMouse ? Theme.accent : Theme.text
                    text: "󰁠"

                    MouseArea {
                        id: upArea
                        anchors.fill: parent
                        anchors.margins: -3
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mediaEdgeWindow.cyclePlayer(-1)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.family: "JetBrainsMono NF"
                    font.pixelSize: 15
                    lineHeight: 0.85
                    color: downArea.containsMouse ? Theme.accent : Theme.text
                    text: "󰁆"

                    MouseArea {
                        id: downArea
                        anchors.fill: parent
                        anchors.margins: -3
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mediaEdgeWindow.cyclePlayer(1)
                    }
                }
            }
        }
    }
}
