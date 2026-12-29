import QtQuick 2.12

Rectangle {
    id: button
    property var brand
    property string label: ""
    property bool selected: false
    property bool primary: false
    readonly property bool highlighted: enabled && (selected || pointer.pressed)
    signal activated()
    width: primary ? 248 : 184; height: 68
    radius: height / 2
    color: highlighted ? "#343D4A" : "#80262A30"
    border.width: highlighted ? 3 : 1
    border.color: highlighted ? brand.focusBorder : "#507E8289"
    opacity: enabled ? 1 : 0.45
    Text {
        anchors.centerIn: parent
        width: parent.width - 30
        text: button.label; elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        font.family: button.brand.body; font.pixelSize: 24; font.weight: Font.DemiBold
        color: "#F5F4F1"
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: button.activated()
    }
}
