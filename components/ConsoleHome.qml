import QtQuick 2.12
import "../lib/Library.js" as Library

Item {
    id: home
    property var controller
    property var brand
    readonly property var game: controller.currentGame
    readonly property bool librarySelected: controller.homeIndex === controller.homeGames.length
    readonly property bool hasGame: !!game && !librarySelected
    function position(index) { gameStrip.positionViewAtIndex(index, ListView.Contain); }

    // Scene artwork may fill the screen. Covers/logos stay fitted in the strip.
    GameArtwork {
        id: scene
        objectName: "consoleBackground"
        x: fitted ? parent.width * 0.62 : 0
        y: fitted ? parent.height * 0.38 : 0
        width: fitted ? parent.width * 0.35 : parent.width
        height: fitted ? parent.height * 0.50 : parent.height
        z: fitted ? 1 : 0
        game: home.hasGame ? home.game : null
        enabledArtwork: home.controller.artworkEnabled && home.visible
        roles: Library.mediaRoles(home.controller.homeMediaStyle, "home")
        // At least 720p for the 1080p canvas: never enlarge tiny scraped shots.
        minimumSceneWidth: 1280
        minimumSceneHeight: 720
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#F20B0E13" }
            GradientStop { position: 0.38; color: "#BF0B0E13" }
            GradientStop { position: 0.72; color: "#350B0E13" }
            GradientStop { position: 1; color: "#120B0E13" }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#D00B0E13" }
            GradientStop { position: 0.18; color: "#000B0E13" }
            GradientStop { position: 0.60; color: "#000B0E13" }
            GradientStop { position: 1; color: "#F50B0E13" }
        }
    }
    Image {
        visible: !scene.ready
        x: parent.width * 0.69; y: parent.height * 0.37
        width: parent.width * 0.19; height: parent.height * 0.34
        source: "../assets/branding/zaman-bird.png"
        fillMode: Image.PreserveAspectFit; opacity: 0.09
    }
    Text {
        x: 92; y: 144
        text: home.controller.hasRecent ? "Recently played" : "Your games"
        font.family: home.brand.body; font.pixelSize: 19; color: "#C4C7CC"
    }
    ListView {
        id: gameStrip
        objectName: "consoleGameStrip"
        x: 80; y: 188; width: parent.width - 160; height: 190
        orientation: ListView.Horizontal; spacing: 12; clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: home.controller.reducedMotion ? 0 : 140
        currentIndex: home.controller.homeIndex
        model: home.controller.homeGames.length + 1
        delegate: Item {
            id: tile
            readonly property bool allGames: index === home.controller.homeGames.length
            readonly property var tileGame: allGames ? null : home.controller.homeGames[index]
            readonly property bool current: index === home.controller.homeIndex
            readonly property bool focused: current && home.controller.zone === "shelf" && !home.controller.modal
            width: 158; height: gameStrip.height
            Rectangle {
                id: frame
                anchors.horizontalCenter: parent.horizontalCenter; y: 0
                width: tile.current ? 154 : 124; height: width; radius: 13
                color: tile.focused ? "#343D4A" : "#CC191E27"
                border.width: tile.focused ? 3 : 1
                border.color: tile.focused ? home.brand.focusBorder : "#507F8997"
                Behavior on width { enabled: !home.controller.reducedMotion; NumberAnimation { duration: 120 } }
                GameArtwork {
                    id: art
                    anchors.fill: parent; anchors.margins: 9
                    game: tile.tileGame
                    enabledArtwork: home.visible
                    roles: Library.mediaRoles(home.controller.homeMediaStyle, "home")
                }
                Text {
                    anchors.centerIn: parent; width: parent.width - 24
                    visible: !art.ready && !tile.allGames
                    text: tile.tileGame ? tile.tileGame.title : ""
                    font.family: home.brand.body; font.pixelSize: 19; font.weight: Font.DemiBold
                    color: "#EBEAE7"; wrapMode: Text.WordWrap; maximumLineCount: 3
                    elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter
                }
                Grid {
                    visible: tile.allGames
                    anchors.centerIn: parent; columns: 2; spacing: 8
                    Repeater { model: 4; Rectangle { width: 23; height: 23; radius: 4; color: "#E0D3BF" } }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        home.controller.homeIndex = index; home.controller.zone = "shelf";
                        home.controller.forceActiveFocus(); home.position(index);
                    }
                    onDoubleClicked: { home.controller.homeIndex = index; home.controller.accept(); }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter; y: frame.height + 13
                width: 154; horizontalAlignment: Text.AlignHCenter
                visible: tile.current || tile.allGames
                text: tile.allGames ? "All games" : tile.tileGame ? tile.tileGame.title : ""
                font.family: home.brand.body; font.pixelSize: 17; color: "#D8D8D6"; elide: Text.ElideRight
            }
        }
    }
    Column {
        x: 92; y: Math.max(413, parent.height * 0.46)
        width: parent.width * 0.57; spacing: 19
        Text {
            text: home.hasGame ? "Category: " + Library.collection(home.game) : "Your collection"
            width: parent.width; elide: Text.ElideRight
            font.family: home.brand.body; font.pixelSize: 20; color: home.brand.gold
        }
        Text {
            objectName: "consoleGameTitle"
            width: parent.width; height: 150
            text: home.hasGame ? home.game.title : home.controller.games.length ? "All your games.\nOne place." : "Welcome to Zaman."
            font.family: home.brand.body; font.weight: Font.DemiBold
            font.pixelSize: 66; minimumPixelSize: 40; fontSizeMode: Text.Fit
            wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
            color: "#F5F4F0"
        }
        Text {
            width: parent.width; height: 62
            text: home.hasGame ? (home.game.summary || Library.metadata(home.game))
                : home.controller.games.length ? home.controller.games.length + " games in your library. Browse by category or find a favorite."
                : "Add games through Preferences → Transfer Games."
            font.family: home.brand.body; font.pixelSize: 25
            color: "#D0D2D6"; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
        }
        Row {
            spacing: 16
            ConsoleButton {
                objectName: "consolePlay"
                brand: home.brand; primary: true
                label: home.hasGame ? (home.controller.launching ? "Launching…" : "Play") : "Open library"
                selected: !home.controller.modal && home.controller.zone === "hero" && home.controller.heroAction === 0
                enabled: !home.controller.launching
                onActivated: {
                    home.controller.zone = "hero"; home.controller.heroAction = 0;
                    home.controller.forceActiveFocus(); home.controller.accept();
                }
            }
            ConsoleButton {
                brand: home.brand; label: "Game details"; visible: home.hasGame
                selected: !home.controller.modal && home.controller.zone === "hero" && home.controller.heroAction === 1
                enabled: !home.controller.launching
                onActivated: {
                    home.controller.zone = "hero"; home.controller.heroAction = 1;
                    home.controller.forceActiveFocus(); home.controller.showDetails(home.game);
                }
            }
        }
    }
}
