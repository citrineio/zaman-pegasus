import QtQuick 2.12
import "../lib/Library.js" as Library

SelectionSurface {
    id: card
    property var game
    property bool reducedMotion: true
    property bool artworkEnabled: true
    property string mediaStyle: "cover"
    property string mediaContext: "library"
    // Focus is an outline/raised panel; selected artwork and text stay positive.
    border.width: selected ? 3 : 1
    border.color: selected ? brand.focusBorder : brand.line
    gradient: Gradient {
        GradientStop { position: 0; color: card.selected ? "#343D4A" : card.brand.panelTop }
        GradientStop { position: 1; color: card.selected ? "#29323E" : card.brand.panel }
    }
    signal chosen()
    signal opened()
    Rectangle {
        id: artwork
        x: 8; y: 8; width: parent.width - 16; height: parent.height - 88
        radius: 8; color: brand.panelBottom; clip: true
        Text {
            objectName: "cardArtworkFallback"
            visible: !cardArt.ready
            anchors.centerIn: parent; width: parent.width - 36
            text: game ? game.title : ""; wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter; maximumLineCount: 3; elide: Text.ElideRight
            font.family: brand.heading; font.weight: Font.DemiBold; font.pixelSize: Math.min(30, parent.width / 8)
            color: brand.ivory
        }
        GameArtwork {
            id: cardArt
            objectName: "cardArtwork"
            anchors.fill: parent; anchors.margins: 2
            game: card.game
            enabledArtwork: card.artworkEnabled
            roles: Library.mediaRoles(card.mediaStyle, card.mediaContext)
        }
        Rectangle {
            visible: game ? game.favorite : false
            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
            width: 32; height: 32; radius: 10; color: brand.panel
            border.width: 1; border.color: brand.line
            Text { anchors.centerIn: parent; text: "★"; color: brand.gold; font.pixelSize: 21 }
        }
    }
    Text {
        x: 16; y: artwork.y + artwork.height + 11; width: parent.width - 32
        text: game ? game.title : ""; elide: Text.ElideRight
        font.family: brand.heading; font.weight: Font.DemiBold; font.pixelSize: 22
        color: brand.text
    }
    Text {
        x: 16; y: artwork.y + artwork.height + 44; width: parent.width - 32
        text: Library.collection(game).toUpperCase(); elide: Text.ElideRight
        font.family: brand.mono; font.pixelSize: 14
        color: card.selected ? "#CFD1D5" : brand.dim
    }
    MouseArea { anchors.fill: parent; onClicked: card.chosen(); onDoubleClicked: card.opened() }
}
