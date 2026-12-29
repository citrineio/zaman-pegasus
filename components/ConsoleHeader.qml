import QtQuick 2.12

Item {
    id: header
    property var controller
    property var brand
    height: 124
    Image {
        x: 80; y: 46; width: 43; height: 43
        source: "../assets/branding/zaman-bird.png"; fillMode: Image.PreserveAspectFit
    }
    Row {
        x: 168; y: 40; spacing: 28
        Repeater {
            model: ["Games", "Library", "Favorites", "Preferences"]
            delegate: Rectangle {
                width: heading.implicitWidth + 30; height: 58
                radius: 9
                color: "transparent"
                border.width: header.controller.zone === "nav" && header.controller.page === index && !header.controller.modal ? 2 : 0
                border.color: header.brand.gold
                Text {
                    id: heading
                    anchors.centerIn: parent; text: modelData
                    font.family: header.brand.body; font.pixelSize: 25
                    font.weight: header.controller.page === index ? Font.DemiBold : Font.Normal
                    color: header.controller.page === index ? "#F7F6F2" : "#B8BBC0"
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter; y: parent.height + 5
                    width: 25; height: 3; radius: 1.5
                    color: header.brand.gold; visible: header.controller.page === index
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: { header.controller.switchPage(index); header.controller.enterContent(); header.controller.forceActiveFocus(); }
                }
            }
        }
    }
    Text {
        x: parent.width - 370; y: 56
        text: "ZAMAN"; font.family: header.brand.body; font.pixelSize: 18
        font.letterSpacing: 4; color: "#DDD8CF"
    }
}
