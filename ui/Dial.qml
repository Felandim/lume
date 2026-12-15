import QtQuick
import QtQuick.Shapes
import QtQuick.Effects

Item {
    id: dial
    width: 360; height: width
    required property bool exposed
    property real fraction: 1
    function refresh() {
        sweep.stop()
        fraction = countdown.duration ? countdown.milliseconds/(1000*countdown.duration) : 0
        if (exposed && countdown.running) {
            sweep.duration = countdown.milliseconds
            sweep.from = fraction
            sweep.start()
        }
    }
    NumberAnimation { id: sweep; target: dial; property: "fraction"; to: 0 }
    Connections { target: countdown; function onChanged() { dial.refresh() } }
    onExposedChanged: if (exposed) countdown.refresh(); else sweep.stop()
    Rectangle {
        anchors.centerIn: parent; width: 336; height: width; radius: 168
        border.color: "#22ffffff"; color: "#62000000"
    }
    Rectangle {
        anchors.centerIn: parent; width: 322; height: width; radius: 161
        border.width: 10; border.color: "#303030"; color: "transparent"
    }
    Repeater {
        model: 60
        Item {
            required property int index
            anchors.fill: parent; rotation: index*6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 36; width: index%5 ? 1 : 2; height: index%5 ? 4 : 9
                radius: 1; color: index%5 ? "#50bcbcbc" : "#9deeeeee"
            }
        }
    }
    Shape {
        id: arc
        anchors.fill: parent
        visible: dial.fraction > 0
        layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
        layer.samples: 4
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowBlur: 0.45
            shadowColor: "#64ffffff"; shadowVerticalOffset: 0
        }
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 50; y1: 64; x2: 310; y2: 300
                GradientStop { position: 0; color: "#ffffff" }
                GradientStop { position: 0.48; color: "#e5e5e5" }
                GradientStop { position: 1; color: "#adadad" }
            }
            startX: 180; startY: 19
            PathAngleArc { centerX: 180; centerY: 180; radiusX: 161; radiusY: 161
                startAngle: -90; sweepAngle: 360*dial.fraction; moveToStart: false }
            PathAngleArc { centerX: 180; centerY: 180; radiusX: 151; radiusY: 151
                startAngle: -90+360*dial.fraction; sweepAngle: -360*dial.fraction; moveToStart: false }
            PathLine { x: 180; y: 19 }
        }
    }
    Rectangle {
        visible: dial.fraction > 0
        x: 175; y: 19; width: 10; height: 10; radius: 5; color: "#efefef"
    }
    Item {
        anchors.fill: parent; rotation: 360*dial.fraction
        visible: dial.fraction > 0
        Rectangle {
            x: 167; y: 11; width: 26; height: 26; radius: 13; color: "#40ffffff"
            Rectangle {
                anchors.centerIn: parent; width: 15; height: 15; radius: 8
                color: "white"; border.color: "#f5f5f5"; border.width: 2
            }
        }
    }
    component Separator: Column {
        spacing: 14; anchors.verticalCenter: parent.verticalCenter
        Repeater { model: 2; Rectangle { width: 6; height: 6; radius: 3; color: "#ababab" } }
    }
    Row {
        anchors.centerIn: parent; spacing: 3
        Unit { factor: 3600; label: "horas" }
        Separator {}
        Unit { factor: 60; label: "minutos" }
        Separator {}
        Unit { factor: 1; label: "segundos" }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter; y: 226
        opacity: countdown.running || countdown.paused ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 220 } }
        text: countdown.paused ? "PAUSADO" : "EM CURSO"
        font { family: "Cantarell"; pixelSize: 12; weight: Font.DemiBold; letterSpacing: 2 }
        color: "#dddddd"
    }
}
