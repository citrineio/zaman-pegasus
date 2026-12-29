import QtQuick 2.12
import "../lib/Library.js" as Library

Item {
    id: home
    property var controller
    property var brand
    readonly property bool allGames: controller.homeIndex === controller.homeGames.length
    readonly property var game: allGames ? null : controller.currentGame
    function position(index) { gameStrip.positionViewAtIndex(index, ListView.Contain); }
    onVisibleChanged: if (visible) Qt.callLater(function() { home.position(home.controller.homeIndex); })

    // Shelf keeps artwork inside its tiles; no enlarged scene behind the UI.
    Rectangle { anchors.fill: parent; color: "#171A1F" }
    Text {
        x: 86; y: 173; width: parent.width - 172
        text: home.controller.hasRecent ? "Recently played" : "Your games"
        color: home.brand.muted; font.family: home.brand.body; font.pixelSize: 22
    }
    Text {
        objectName: "shelfGameTitle"
        x: 86; y: 218; width: parent.width - 172; height: 100
        text: home.allGames ? "All games" : Library.displayTitle(home.game)
        color: home.brand.text; font.family: home.brand.heading; font.weight: Font.DemiBold
        font.pixelSize: 44; minimumPixelSize: 30; fontSizeMode: Text.Fit
        wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
    ListView {
        id: gameStrip
        objectName: "shelfGameStrip"
        x: 76; y: 345; width: parent.width - 152; height: 332
        model: home.controller.homeGames.length + 1
        currentIndex: home.controller.homeIndex
        orientation: ListView.Horizontal; spacing: 20; clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: home.controller.reducedMotion ? 0 : 150
        delegate: Item {
            id: tile
            width: 300; height: gameStrip.height
            readonly property bool allGames: index === home.controller.homeGames.length
            readonly property var game: allGames ? null : home.controller.homeGames[index]
            readonly property bool focused: index === home.controller.homeIndex
                && home.controller.zone === "shelf" && !home.controller.modal
            Rectangle {
                x: 4; y: 4; width: 292; height: 312; radius: 10
                color: tile.focused ? "#323942" : "#242930"
                border.width: tile.focused ? 4 : 1
                border.color: tile.focused ? home.brand.focusBorder : "#48505A"
                GameArtwork {
                    id: art
                    anchors.fill: parent; anchors.margins: 12
                    game: tile.game; enabledArtwork: home.visible
                    roles: Library.mediaRoles(home.controller.homeMediaStyle, "home")
                }
                Grid {
                    visible: tile.allGames
                    anchors.centerIn: parent; columns: 2; spacing: 12
                    Repeater { model: 4; Rectangle { width: 40; height: 40; radius: 4; color: home.brand.ivory } }
                }
                Text {
                    anchors.centerIn: parent; width: parent.width - 40
                    visible: !tile.allGames && !art.ready
                    text: Library.displayTitle(tile.game)
                    color: home.brand.text; font.family: home.brand.body
                    font.pixelSize: 28; font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap; maximumLineCount: 5; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        home.controller.homeIndex = index; home.controller.zone = "shelf";
                        home.controller.forceActiveFocus(); home.position(index);
                    }
                    onDoubleClicked: {
                        home.controller.homeIndex = index; home.controller.zone = "shelf";
                        home.controller.accept();
                    }
                }
            }
        }
    }
    Text {
        x: 86; y: 700; width: parent.width - 172
        text: home.allGames ? (home.controller.games.length ? home.controller.games.length + " games in your library"
            : "Add games through Preferences → Transfer Games")
            : "Category: " + Library.collection(home.game)
        color: home.brand.muted; font.family: home.brand.body; font.pixelSize: 23
        elide: Text.ElideRight
    }
    Row {
        y: 790; anchors.horizontalCenter: parent.horizontalCenter; spacing: 30
        Repeater {
            model: ["Library", "Favorites", "Search", "Preferences"]
            delegate: Item {
                id: shortcut
                width: 170; height: 136
                readonly property bool focused: home.controller.zone === "shortcuts"
                    && home.controller.shortcutIndex === index && !home.controller.modal
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 92; height: 92; radius: 46
                    color: shortcut.focused ? "#37404A" : "#262C34"
                    border.width: shortcut.focused ? 3 : 1
                    border.color: shortcut.focused ? home.brand.focusBorder : "#4C5662"
                    Canvas {
                        anchors.centerIn: parent; width: 48; height: 48
                        property color ink: shortcut.focused ? home.brand.focusBorder : home.brand.ivory
                        onInkChanged: requestPaint()
                        onPaint: {
                            var c = getContext("2d"); c.clearRect(0, 0, width, height);
                            c.strokeStyle = ink; c.fillStyle = ink; c.lineWidth = 3;
                            c.lineCap = "round"; c.lineJoin = "round";
                            if (index === 0) {
                                for (var n = 0; n < 4; ++n) c.fillRect(6 + (n % 2) * 21, 6 + Math.floor(n / 2) * 21, 14, 14);
                            } else if (index === 1) {
                                c.beginPath(); c.moveTo(24, 40);
                                c.bezierCurveTo(0, 24, 2, 5, 15, 7); c.bezierCurveTo(20, 7, 23, 11, 24, 14);
                                c.bezierCurveTo(30, 0, 47, 7, 43, 22); c.bezierCurveTo(40, 31, 30, 37, 24, 40); c.fill();
                            } else if (index === 2) {
                                c.beginPath(); c.arc(20, 20, 13, 0, Math.PI * 2); c.stroke();
                                c.beginPath(); c.moveTo(30, 30); c.lineTo(42, 42); c.stroke();
                            } else {
                                for (var row = 0; row < 3; ++row) {
                                    var y = 11 + row * 13, x = row === 1 ? 30 : 16;
                                    c.beginPath(); c.moveTo(6, y); c.lineTo(42, y); c.stroke();
                                    c.fillRect(x - 3, y - 5, 6, 10);
                                }
                            }
                        }
                    }
                }
                Text {
                    y: 107; width: parent.width; horizontalAlignment: Text.AlignHCenter
                    text: modelData; color: shortcut.focused ? home.brand.text : home.brand.muted
                    font.family: home.brand.body; font.pixelSize: 23
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        home.controller.shortcutIndex = index; home.controller.zone = "shortcuts";
                        home.controller.forceActiveFocus(); home.controller.activateShortcut();
                    }
                }
            }
        }
    }
}
