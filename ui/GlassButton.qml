import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: b
    property string glyph: ""
    property string hint: ""
    property bool primary: false
    property bool selected: false
    property bool bare: false
    property int size: 15
    property color ink: primary ? "#111111" : selected ? "#ffffff" : "#eeeeee"
    hoverEnabled: true
    Accessible.name: hint || text
    ToolTip {
        visible: b.hovered && !!b.hint && !b.pressed
        delay: 750
        text: b.hint
        padding: 9
        contentItem: Text {
            text: b.hint; color: "#efefef"
            font { family: "Cantarell"; pixelSize: 13 }
        }
        background: Rectangle {
            radius: 11; color: "#fa242424"; border.color: "#33ffffff"
        }
    }
    opacity: enabled ? 1 : 0.52
    scale: down ? 0.92 : hovered ? 1.045 : 1
    Behavior on scale { NumberAnimation { duration: b.down ? 85 : 265; easing.type: Easing.OutBack } }
    Behavior on opacity { NumberAnimation { duration: 180 } }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    background: Rectangle {
        radius: height/2
        antialiasing: true
        gradient: Gradient {
            orientation: b.primary ? Gradient.Horizontal : Gradient.Vertical
            GradientStop { position: 0; color: b.primary ? "#ffffff" : b.selected ? "#48ffffff" : b.bare ? "transparent" : "#1dffffff" }
            GradientStop { position: 1; color: b.primary ? "#dedede" : b.selected ? "#30ffffff" : b.bare ? "transparent" : "#0affffff" }
        }
        border.color: b.visualFocus ? "white" : b.primary ? "#91ffffff" : b.selected ? "#acffffff" : b.bare ? "transparent" : "#25ffffff"
        Rectangle {
            anchors.fill: parent; radius: height/2
            color: "white"; opacity: b.hovered ? 0.11 : 0
            Behavior on opacity { NumberAnimation { duration: 140 } }
        }
    }
    contentItem: Item {
        Row {
            anchors.centerIn: parent; spacing: 9
            Glyph {
                visible: !!b.glyph; name: b.glyph; ink: b.ink
                width: b.primary ? 21 : b.height > 48 ? 24 : 18
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                visible: !!text; text: b.text; color: b.ink
                font { family: "Cantarell"; pixelSize: b.size; weight: b.primary ? Font.Bold : Font.DemiBold }
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
