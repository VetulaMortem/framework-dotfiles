import QtQuick
import QtQuick.Controls
import Quickshell.Wayland
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import ".."

PanelWindow {
    id: root

    property string wallpaperDir: "file:///home/vetula/.assets/wallpapers"
    property bool showWindow: false
    
    width: 800
    height: 160
    anchors.bottom: true
    color: "transparent"
    visible: showWindow
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-wallpaperswitcher"

    // FolderListModel bleibt draußen, damit es immer bereit ist
    FolderListModel {
        id: folderModel
        folder: root.wallpaperDir
        nameFilters: ["*.png", "*.jpg", "*.jpeg"]
        showFiles: true
        sortField: FolderListModel.Name
    }

    // Prozess zum Auslesen des aktuellen Wallpapers
    Process {
        id: getCurrentWallpaper
        command: ["realpath", "/home/vetula/.assets/eDP-1"]
        stdout: SplitParser {
            onRead: data => {
                let currentPath = data.trim()
                // Prüfen ob die ListView im Loader existiert, bevor wir darauf zugreifen
                if (switcherLoader.item && switcherLoader.item.listView) {
                    let lv = switcherLoader.item.listView
                    for (let i = 0; i < folderModel.count; i++) {
                        let fileUrl = folderModel.get(i, "fileUrl").toString()
                        if (fileUrl.includes(currentPath) || currentPath.endsWith(folderModel.get(i, "fileName"))) {
                            lv.currentIndex = i
                            lv.positionViewAtIndex(i, ListView.Center)
                            break
                        }
                    }
                }
            }
        }
    }

    function selectWallpaper(filePath) {
        let cleanPath = filePath.replace("file://", "")
        wallpaperProcess.command = ["/home/vetula/.scripts/bgandtheme.sh", cleanPath]
        wallpaperProcess.running = true
        showWindow = false
    }

    IpcHandler {
        target: "wallpaperswitcher"
        function toggle(): void {
            showWindow = !showWindow
            if (showWindow) {
                getCurrentWallpaper.running = true
            }
        }
    }

    Process {
        id: wallpaperProcess
    }

    // DER LOADER: Lädt die UI nur, wenn showWindow true ist, 
    // und vernichtet sie (und den RAM-Cache der Bilder) komplett, wenn false.
    Loader {
        id: switcherLoader
        anchors.fill: parent
        active: root.showWindow

        sourceComponent: Rectangle {
            id: contentRect
            // Hier machen wir die listView nach außen hin erreichbar
            property alias listView: listView

            color: Theme.background
            border.color: Theme.border
            border.width: Theme.width
            topLeftRadius: Theme.radius * 4
            topRightRadius: Theme.radius * 4
            implicitWidth: parent.width
            implicitHeight: parent.height
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -3

            ListView {
                id: listView
                anchors.fill: parent
                anchors.margins: 20
                orientation: ListView.Horizontal
                spacing: 5
                clip: true
                focus: true
		model: folderModel

		Component.onCompleted: {
                        forceActiveFocus();
                    }

                delegate: Rectangle {
                    required property int index
                    required property url fileUrl
                    required property string fileName

                    implicitWidth: listView.currentIndex === index ? 180 : 50
                    implicitHeight: 120
                    color: Theme.primary
                    radius: 8
                    border.color: listView.currentIndex === index ? Theme.secondary : "transparent"
                    border.width: 3

                    Image {
                        anchors.fill: parent
                        anchors.margins: 4
                        source: fileUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            listView.currentIndex = index
                            root.selectWallpaper(fileUrl.toString())
                        }
                    }
                }

                Keys.onReturnPressed: {
                    if (currentItem) {
                        root.selectWallpaper(currentItem.fileUrl.toString())
                    }
                }
            }
        }
    }
}
