import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import Qt.labs.folderlistmodel 2.15
import Qt.labs.platform 1.1 as Platform

ApplicationWindow {
    id: win
    visible: true
    width: 900
    height: 620
    flags: Qt.FramelessWindowHint | Qt.Window
    color: "transparent"
    title: "Image Viewer"

    property int currentIndex: 0


    // Backplate
    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#1d1f21"
        border.color: "#2b2f33"
        border.width: 1
    }

    // ----- Custom Titlebar -----
    Rectangle {
        id: titlebar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 44
        color: "#262a2e"
        radius: 12

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Text {
                text: "🖼  Image Viewer"
                color: "#e6e6e6"
                font.pixelSize: 16
                Layout.fillWidth: true
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Button {
                id: minBtn
                hoverEnabled: true
                background: Rectangle {
                    implicitWidth: 36
                    implicitHeight: 28
                    radius: 8
                    color: minBtn.down ? "#3a3f44" : (minBtn.hovered ? "#33383d" : "#2b2f33")
                }
                contentItem: Text { text: "—"; color: "#d0d0d0"; anchors.centerIn: parent; font.pixelSize: 16 }
                onClicked: win.showMinimized()
                ToolTip.visible: hovered
                ToolTip.text: "Minimize"
            }

            Button {
                id: closeBtn
                hoverEnabled: true
                background: Rectangle {
                    implicitWidth: 36
                    implicitHeight: 28
                    radius: 8
                    color: closeBtn.down ? "#b33939" : (closeBtn.hovered ? "#ff4c4c" : "#3a3f44")
                }
                contentItem: Text { text: "✕"; color: "white"; anchors.centerIn: parent; font.pixelSize: 14 }
                onClicked: Qt.quit()
                ToolTip.visible: hovered
                ToolTip.text: "Close"
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: win.startSystemMove()
        }
    }

    // ----- Main Layout -----
    ColumnLayout {
        anchors.top: titlebar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        spacing: 10

        // Toolbar
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                id: openBtn
                text: "📂 Open Folder"
                hoverEnabled: true
                background: Rectangle {
                    implicitWidth: 140
                    implicitHeight: 40
                    radius: 10
                    color: openBtn.down ? "#2367a2" : (openBtn.hovered ? "#1f5e94" : "#1a5a94")
                }
                contentItem: Text { text: openBtn.text; color: "white"; anchors.centerIn: parent; font.pixelSize: 14; font.bold: true }
                onClicked: folderDlg.open()
            }

            Button {
                id: prevBtn
                text: "◀ Prev"
                hoverEnabled: true
                enabled: folderModel.count > 0 && currentIndex > 0
                background: Rectangle {
                    implicitWidth: 100
                    implicitHeight: 40
                    radius: 10
                    color: prevBtn.enabled ? (prevBtn.down ? "#50565c" : (prevBtn.hovered ? "#444a50" : "#3b4147")) : "#2b2f33"
                }
                contentItem: Text { text: prevBtn.text; color: prevBtn.enabled ? "#e6e6e6" : "#666"; anchors.centerIn: parent; font.pixelSize: 14; font.bold: true }
                onClicked: if (currentIndex > 0) currentIndex--
            }

            Button {
                id: nextBtn
                text: "Next ▶"
                hoverEnabled: true
                enabled: folderModel.count > 0 && currentIndex < folderModel.count - 1
                background: Rectangle {
                    implicitWidth: 100
                    implicitHeight: 40
                    radius: 10
                    color: nextBtn.enabled ? (nextBtn.down ? "#50565c" : (nextBtn.hovered ? "#444a50" : "#3b4147")) : "#2b2f33"
                }
                contentItem: Text { text: nextBtn.text; color: nextBtn.enabled ? "#e6e6e6" : "#666"; anchors.centerIn: parent; font.pixelSize: 14; font.bold: true }
                onClicked: if (currentIndex < folderModel.count - 1) currentIndex++
            }

            Item { Layout.fillWidth: true }

            Text {
                text: folderModel.count > 0 ? (currentIndex + 1) + " / " + folderModel.count : "No images"
                color: "#a9b0b8"
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Viewer
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 10
            color: "#0f1113"
            border.color: "#2b2f33"

            Image {
                id: img
                anchors.fill: parent
                anchors.margins: 8
                source: folderModel.count > 0 ? folderModel.get(currentIndex, "fileURL") : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                cache: false
                smooth: true
            }
        }
    }

    // ----- Folder Dialog (Qt.labs.platform) -----
    Platform.FolderDialog {
        id: folderDlg
        onAccepted: {
            folderModel.folder = folderDlg.folder      // both are QUrls
            currentIndex = 0
        }
    }

    // ----- Folder Model -----
    FolderListModel {
        id: folderModel
        nameFilters: ["*.png", "*.jpg", "*.jpeg"]
        showDirs: false
        sortField: FolderListModel.Name
        sortReversed: false
    }


}
