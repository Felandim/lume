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
    property color ink: primary ? "#101531" : selected ? "#acfff2" : "#f3f3ff"
    hoverEnabled: true
    Accessible.name: hint || text
    ToolTip {
        visible: b.hovered && !!b.hint && !b.pressed
        delay: 750
        text: b.hint
        padding: 9
        contentItem: Text {
            text: b.hint; color: "#eefaff"
            font { family: "Cantarell"; pixelSize: 13 }
        }
        background: Rectangle {
            radius: 11; color: "#fa212b43"; border.color: "#50b0cce8"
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
            GradientStop { position: 0; color: b.primary ? "#82f4da" : b.selected ? "#4043f9dc" : b.bare ? "transparent" : "#20edeaff" }
            GradientStop { position: 1; color: b.primary ? "#8bcaff" : b.selected ? "#2261c7fa" : b.bare ? "transparent" : "#0df1f3ff" }
        }
        border.color: b.visualFocus ? "white" : b.primary ? "#91ffffff" : b.selected ? "#9185f7e4" : b.bare ? "transparent" : "#27e4efff"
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
