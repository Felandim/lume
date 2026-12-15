import QtQuick
import QtQuick.Shapes
import QtQuick.Effects

Window {
    id: win
    title: "Lume"
    property bool pinned: false
    property real ratio: Math.min(1, (Screen.desktopAvailableHeight-28)/640, Screen.width/450)
    width: Math.round(450*ratio); height: Math.round(640*ratio)
    minimumWidth: Math.round(450*ratio)
    minimumHeight: Math.round(640*ratio)
    readonly property bool expanded: visibility === Window.Maximized || visibility === Window.FullScreen
    property bool wasMaximized: false
    // Some Wayland compositors leave the last fullscreen geometry on restore.
    onVisibilityChanged: if (win.visibility === Window.Windowed && Qt.platform.pluginName.startsWith("wayland"))
        restoreSize.restart()
    Timer {
        id: restoreSize
        interval: 150
        onTriggered: if (win.visibility === Window.Windowed) {
            win.width = win.minimumWidth
            win.height = win.minimumHeight
        }
    }
    function maximize() { if (expanded) showNormal(); else showMaximized() }
    function fullscreen() {
        if (visibility === Window.FullScreen) {
            if (wasMaximized) showMaximized()
            else showNormal()
        } else {
            wasMaximized = visibility === Window.Maximized
            showFullScreen()
        }
    }
    Shortcut { sequence: "F11"; onActivated: win.fullscreen() }
    Shortcut { sequence: "Escape"; enabled: win.expanded
        onActivated: { if (win.visibility === Window.FullScreen) win.fullscreen(); else win.showNormal() }
    }
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (pinned ? Qt.WindowStaysOnTopHint : 0)
    readonly property bool editing: !countdown.running && !countdown.paused
    function toggle() { panel.forceActiveFocus(); countdown.toggle() }
    Shortcut { sequence: "Space"; onActivated: win.toggle() }
    Shortcut { sequence: "Ctrl+R"; onActivated: countdown.reset() }
    Shortcut { sequence: "Ctrl+Q"; onActivated: win.close() }
    Shortcut { sequence: "Ctrl+T"; onActivated: win.pinned = !win.pinned }
    Rectangle {
        id: panel
        width: win.width/scale; height: win.height/scale
        scale: win.expanded ? Math.min(1.35,win.height/740,win.width/450) : win.ratio
        transformOrigin: Item.TopLeft
        radius: win.expanded ? 0 : 30; focus: true
        gradient: Gradient {
            GradientStop { position: 0; color: "#161616" }
            GradientStop { position: 0.64; color: "#0c0c0c" }
            GradientStop { position: 1; color: "#090909" }
        }
        Shape {
            anchors.fill: parent
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: 67; centerY: 122; focalX: 67; focalY: 122; centerRadius: 295
                    GradientStop { position: 0; color: "#12ffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
                PathRectangle { width: panel.width; height: panel.height; radius: panel.radius }
            }
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: panel.width-70; centerY: panel.height-251; focalX: panel.width-70; focalY: panel.height-251; centerRadius: 280
                    GradientStop { position: 0; color: "#0cffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
                PathRectangle { width: panel.width; height: panel.height; radius: panel.radius }
            }
        }
        MouseArea {
            anchors.fill: parent
            onPressed: panel.forceActiveFocus()
            onDoubleClicked: win.maximize()
            onPositionChanged: if (pressed && !win.expanded) win.startSystemMove()
        }
        Row {
            x: 29; y: 24; spacing: 9
            Image { width: 32; height: 32; source: "../assets/io.lume.Timer.png"; mipmap: true }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Lume"; color: "#f8f8f8"
                font { family: "Quicksand"; pixelSize: 23; weight: Font.Bold; letterSpacing: -0.8 }
            }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 23; y: 23; spacing: 8
            GlassButton {
                width: 34; height: 34; glyph: "pin"; selected: win.pinned
                hint: win.pinned ? "Desafixar janela" : "Manter sempre visível"
                onClicked: win.pinned = !win.pinned
            }
            GlassButton { width: 34; height: 34; glyph: "min"; hint: "Minimizar"; onClicked: win.showMinimized() }
            GlassButton {
                width: 34; height: 34; glyph: win.expanded ? "restore" : "maximize"
                hint: win.expanded ? "Restaurar" : "Maximizar"
                onClicked: win.maximize()
            }
            GlassButton { width: 34; height: 34; glyph: "close"; hint: "Fechar"; onClicked: win.close() }
        }
        Dial {
            id: dial
            anchors.horizontalCenter: parent.horizontalCenter
            y: 74 + (panel.height-640)/2
            scale: Math.min((panel.height-280)/360,(panel.width-30)/360)
            exposed: win.visible && win.visibility !== Window.Minimized
        }
        Item {
            width: 450; height: 210; anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            SavedTimes {
                anchors.horizontalCenter: parent.horizontalCenter; y: 4
                visible: win.editing && !countdown.finished
            }
            Row {
                visible: !win.editing || countdown.finished
                anchors.horizontalCenter: parent.horizontalCenter; y: 14; spacing: 7
                Glyph { name: "bell"; ink: "#c2c2c2"; width: 17; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    color: "#bdbdbd"; font { family: "Cantarell"; pixelSize: 14 }
                    text: countdown.finished ? "Tempo esgotado" : countdown.paused ? "Alerta em pausa" :
                          countdown.running ? "Alerta às " + Qt.formatTime(new Date(Date.now()+countdown.milliseconds),"HH:mm:ss") :
                          "Alerta sonoro ativado"
                }
            }
            Row {
                x: 29; y: 57; spacing: 7
                Repeater {
                    model: [1,5,10,15,25,60]
                    GlassButton {
                        required property int modelData
                        width: 59.5; height: 40; size: 14
                        text: modelData + " min"; objectName: text
                        selected: countdown.duration === modelData*60
                        enabled: win.editing
                        onClicked: countdown.configure(modelData*60)
                    }
                }
            }
            GlassButton {
                x: 29; y: 121; width: 62; height: 62; glyph: "reset"
                objectName: "reset"; hint: "Reiniciar"
                onClicked: { panel.forceActiveFocus(); countdown.reset() }
            }
            GlassButton {
                x: 105; y: 121; width: 316; height: 62
                objectName: "toggle"; primary: true; size: 19
                glyph: countdown.running ? "pause" : "play"
                text: countdown.running ? "Pausar" : countdown.paused ? "Retomar" : countdown.finished ? "Repetir" : "Iniciar"
                enabled: countdown.duration > 0 || win.activeFocusItem instanceof TextInput
                onClicked: win.toggle()
            }
        }
        Rectangle {
            visible: !win.expanded
            anchors.fill: parent; radius: 30; color: "transparent"; border.color: "#36ffffff"
        }
    }
}
