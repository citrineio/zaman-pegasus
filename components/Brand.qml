import QtQuick 2.12

QtObject {
    property bool consoleStyle: false
    // Recovered from Quickshell menu revision 11 (2026-10-08).
    readonly property color ink: consoleStyle ? "#0B0E13" : "#080C13"
    readonly property color gold: "#EAC28D"
    readonly property color ivory: consoleStyle ? "#F5F4F0" : "#F0E5D6"
    readonly property color text: "#ECEEF1"
    readonly property color caramel: "#CB986C"
    readonly property color panel: "#12161E"
    readonly property color panelTop: consoleStyle ? "#191D25" : "#171D28"
    readonly property color panelBottom: consoleStyle ? "#191D25" : "#17191F"
    readonly property color muted: "#AEB8C5"
    readonly property color dim: "#97A2B1"
    readonly property color line: "#405D718C"
    readonly property color divider: "#265C6E85"
    readonly property color focusBorder: "#F4D2A4"
    readonly property color selectedText: consoleStyle ? "#F5F4F0" : "#211E1B"
    readonly property color selectedDetail: consoleStyle ? "#CFD1D5" : "#594433"
    readonly property color blue: "#88A8C9"
    readonly property color logo: "#EEE1CF"
    readonly property string heading: "Sans Serif"
    readonly property string body: "Sans Serif"
    readonly property string mono: monoFont.name
    property FontLoader monoFont: FontLoader { source: "../assets/fonts/IBMPlexMono-Regular.ttf" }
}
