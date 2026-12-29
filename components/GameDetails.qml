import QtQuick 2.12
import "../lib/Library.js" as Library
import "../lib/Hints.js" as Hints

Rectangle {
    id: details
    objectName: "gameDetailsPage"
    property var controller
    property var brand
    property string sourceLabel: ""
    readonly property var game: controller.detailGame
    color: "#0B1018"
    function scrollDescription(dy) {
        descriptionScroll.contentY = Math.max(0, Math.min(
            Math.max(0, descriptionScroll.contentHeight - descriptionScroll.height),
            descriptionScroll.contentY + dy * 100));
    }
    function resetDescription() { descriptionScroll.contentY = 0; }

    MouseArea { anchors.fill: parent } // Keep clicks inside this page.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#0B1018" }
            GradientStop { position: 0.57; color: "#101720" }
            GradientStop { position: 1; color: "#21242A" }
        }
    }
    Text {
        x: 92; y: 64
        text: "‹  " + (details.controller.page === 1 ? "Library" : details.controller.page === 2 ? "Favorites" : "Games"); color: "#A6AFBB"
        font.family: details.brand.body; font.pixelSize: 22
        MouseArea { anchors.fill: parent; anchors.margins: -16; onClicked: details.controller.cancel() }
    }
    GameArtwork {
        id: cover
        objectName: "detailsCover"
        x: parent.width * 0.655; y: 208
        width: parent.width * 0.29; height: 640
        game: details.game
        enabledArtwork: details.visible
        roles: ["boxFront", "poster", "tile", "marquee", "logo"]
        fitAllArtwork: true
    }
    Image {
        x: cover.x + cover.width * 0.2; y: cover.y + 130
        width: cover.width * 0.6; height: 300
        visible: !cover.ready
        source: "../assets/branding/zaman-bird.png"
        fillMode: Image.PreserveAspectFit; opacity: 0.12
    }
    Text {
        x: 92; y: 180; width: parent.width * 0.55
        text: Library.collection(details.game)
        color: "#CDAF87"; elide: Text.ElideRight
        font.family: details.brand.body; font.pixelSize: 23
    }
    Text {
        objectName: "detailsTitle"
        x: 88; y: 232; width: parent.width * 0.55; height: 174
        text: Library.displayTitle(details.game)
        color: "#F6F4EF"; wrapMode: Text.WordWrap
        font.family: details.brand.body; font.weight: Font.DemiBold
        font.pixelSize: 70; minimumPixelSize: 40; fontSizeMode: Text.Fit
        maximumLineCount: 2; elide: Text.ElideRight
    }
    Text {
        x: 92; y: 424; width: parent.width * 0.55
        text: Library.metadata(details.game)
        font.family: details.brand.body; font.pixelSize: 23
        color: "#AAB5C3"; elide: Text.ElideRight
    }
    Row {
        objectName: "detailsPrimaryActions"
        x: 92; y: 488; spacing: 18
        ConsoleButton {
            objectName: "detailsPlay"
            brand: details.brand; primary: true
            label: details.controller.launching ? "Launching…" : "Play"
            selected: !details.controller.detailOptionsOpen && details.controller.detailAction === 0
            enabled: !details.controller.launching
            onActivated: { details.controller.detailAction = 0; details.controller.activateDetailAction(); }
        }
        ConsoleButton {
            objectName: "detailsFavorite"
            brand: details.brand; width: 220
            label: details.game && details.game.favorite ? "★  Favorited" : "☆  Favorite"
            selected: !details.controller.detailOptionsOpen && details.controller.detailAction === 1
            onActivated: { details.controller.detailAction = 1; details.controller.activateDetailAction(); }
        }
        ConsoleButton {
            objectName: "detailsOptions"
            brand: details.brand; width: 176; label: "•••  Options"
            visible: details.controller.detailOptions.length > 0
            selected: !details.controller.detailOptionsOpen && details.controller.detailAction === 2
            onActivated: { details.controller.detailAction = 2; details.controller.activateDetailAction(); }
        }
    }
    Text {
        objectName: "gameStorageLabel"
        x: 94; y: 590; width: parent.width * 0.54
        text: {
            var parts = [];
            if (details.game && details.game.developer) parts.push(details.game.developer);
            if (details.sourceLabel) parts.push(details.sourceLabel);
            if (details.game && details.game.playTime > 0) parts.push(Library.duration(details.game.playTime) + " played");
            return parts.join("  ·  ");
        }
        textFormat: Text.PlainText; elide: Text.ElideRight
        font.family: details.brand.body; font.pixelSize: 20; color: "#8593A4"
    }
    Flickable {
        id: descriptionScroll
        objectName: "detailsDescriptionScroll"
        x: 92; y: 658; width: parent.width * 0.51; height: 242
        clip: true; contentWidth: width; contentHeight: detailDescription.height
        boundsBehavior: Flickable.StopAtBounds
        Text {
            id: detailDescription
            width: descriptionScroll.width
            text: details.game ? (details.game.description || details.game.summary || "No description is available for this game yet.") : ""
            textFormat: Text.PlainText; wrapMode: Text.WordWrap
            font.family: details.brand.body; font.pixelSize: 25; lineHeight: 1.28; color: "#BDC6D1"
        }
    }
    Rectangle {
        x: descriptionScroll.x + descriptionScroll.width + 18; y: descriptionScroll.y
        width: 3; height: descriptionScroll.height; radius: 1.5; color: "#25303E"
        visible: descriptionScroll.contentHeight > descriptionScroll.height
        Rectangle {
            width: 3; radius: 1.5; color: "#7E8EA0"
            height: Math.max(24, parent.height * descriptionScroll.height / Math.max(1, descriptionScroll.contentHeight))
            y: (parent.height - height) * descriptionScroll.contentY / Math.max(1, descriptionScroll.contentHeight - descriptionScroll.height)
        }
    }
    NavigationLegend {
        x: 92; y: parent.height - 70; visible: !details.controller.detailOptionsOpen
        brand: details.brand; entries: Hints.forState(details.controller, "details")
    }

    // Installation actions are a deliberate second step, in a vertical drawer.
    Item {
        objectName: "detailsOptionsDrawer"
        anchors.fill: parent; visible: details.controller.detailOptionsOpen
        Rectangle { anchors.fill: parent; color: "#98060A10" }
        MouseArea { anchors.fill: parent; onClicked: details.controller.cancel() }
        Rectangle {
            anchors.right: parent.right; width: 600; height: parent.height; color: "#141B25"
            MouseArea { anchors.fill: parent }
            Rectangle { width: 1; height: parent.height; color: "#2C3949" }
            Text { x: 48; y: 90; text: "Options"; font.family: details.brand.body; font.pixelSize: 42; font.weight: Font.DemiBold; color: "#F6F4EF" }
            Text {
                x: 48; y: 162; width: parent.width - 96; height: 100
                text: Library.displayTitle(details.game); wrapMode: Text.WordWrap
                maximumLineCount: 2; elide: Text.ElideRight
                font.family: details.brand.body; font.pixelSize: 25; color: "#94A2B4"
            }
            NavigationLegend {
                x: 48; y: parent.height - 70
                brand: details.brand; entries: Hints.forState(details.controller, "details")
            }
            Column {
                x: 32; y: 304; width: parent.width - 64; spacing: 14
                Repeater {
                    model: details.controller.detailOptions
                    delegate: Rectangle {
                        readonly property bool active: index === details.controller.detailOptionIndex
                        width: parent.width; height: 100; radius: 9
                        color: active ? "#2A3544" : "transparent"
                        border.width: active ? 2 : 0
                        border.color: active ? details.brand.focusBorder : "transparent"
                        Text {
                            x: 24; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 48
                            text: modelData.label; wrapMode: Text.WordWrap
                            font.family: details.brand.body; font.pixelSize: 25
                            color: modelData.destructive ? "#E2A49D" : "#F3F3EF"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { details.controller.detailOptionIndex = index; details.controller.activateDetailAction(); }
                        }
                    }
                }
            }
        }
    }
}
