import QtQuick 2.12
import "../lib/Library.js" as Library

// Advance through usable roles when a file is missing or a remote shot fails.
Item {
    id: artwork
    property var game
    property var roles: []
    property bool enabledArtwork: true
    readonly property var candidates: enabledArtwork ? Library.artwork(game, roles) : []
    property int candidateIndex: 0
    // Opt-in: small cards and Classic retain their existing behavior.
    property int minimumSceneWidth: 0
    property int minimumSceneHeight: 0
    readonly property bool sufficientResolution: fitted ||
        (image.sourceSize.width >= minimumSceneWidth && image.sourceSize.height >= minimumSceneHeight)
    readonly property bool ready: image.status === Image.Ready && sufficientResolution
    function advanceIfUnusable() {
        if ((image.status === Image.Error || (image.status === Image.Ready && !sufficientResolution))
                && candidateIndex + 1 < candidates.length)
            candidateIndex++;
    }
    onMinimumSceneWidthChanged: advanceIfUnusable()
    onMinimumSceneHeightChanged: advanceIfUnusable()
    property bool fitAllArtwork: false
    readonly property bool fitted: fitAllArtwork || (candidates.length > candidateIndex && candidates[candidateIndex].fit)
    onCandidatesChanged: {
        candidateIndex = 0;
        // Also recheck when two games share the same first image URL.
        Qt.callLater(advanceIfUnusable);
    }
    clip: true
    Image {
        id: image
        anchors.fill: parent
        anchors.margins: artwork.fitted ? 16 : 0
        source: artwork.candidates.length > artwork.candidateIndex ? artwork.candidates[artwork.candidateIndex].url : ""
        sourceSize.width: Math.ceil(artwork.width * 1.5)
        sourceSize.height: Math.ceil(artwork.height * 1.5)
        asynchronous: true
        fillMode: artwork.fitted ? Image.PreserveAspectFit : Image.PreserveAspectCrop
        visible: artwork.ready
        onStatusChanged: artwork.advanceIfUnusable()
    }
}
