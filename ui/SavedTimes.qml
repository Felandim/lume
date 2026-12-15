import QtQuick

Item {
    id: bar
    width: 392; height: 38
    property int page: 0
    readonly property bool paged: presets.values.length > 3
    readonly property int count: paged ? 2 : 3
    readonly property int last: Math.max(0,Math.ceil(presets.values.length/count)-1)
    onLastChanged: page = Math.min(page,last)
    function label(seconds) {
        function two(n) { return String(n).padStart(2,"0") }
        return (seconds >= 3600 ? two(Math.floor(seconds/3600))+":" : "") +
                two(Math.floor(seconds/60)%60)+":"+two(seconds%60)
    }
    function save() {
        bar.forceActiveFocus()
        if (presets.add(countdown.duration)) page = 0
        else {
            message.text = countdown.duration ? "Tempo já disponível" : "Ajuste o tempo primeiro"
            notice.restart()
        }
    }
    Timer { id: notice; interval: 1550 }
    Text {
        id: message; visible: notice.running
        anchors.centerIn: parent; color: "#dddddd"
        font { family: "Cantarell"; pixelSize: 14 }
    }
    Row {
        anchors.centerIn: parent; spacing: 6
        visible: !notice.running
        GlassButton {
            width: presets.values.length ? 34 : 174; height: 34
            bare: !presets.values.length
            text: bare ? "Salvar tempo atual" : ""
            glyph: "plus"; size: 14; hint: "Salvar tempo atual"
            onClicked: bar.save()
        }
        GlassButton {
            visible: bar.paged; width: 30; height: 34; bare: true
            glyph: "up"; rotation: -90; enabled: bar.page > 0
            hint: "Anteriores"; onClicked: bar.page--
        }
        Repeater {
            model: presets.values.slice(bar.count*bar.page,bar.count*(bar.page+1))
            GlassButton {
                id: pill
                required property int modelData
                width: 110; height: 34; rightPadding: 26; leftPadding: 4
                size: 14; text: bar.label(modelData)
                selected: countdown.duration === modelData
                onClicked: { bar.forceActiveFocus(); countdown.configure(modelData) }
                GlassButton {
                    anchors.right: parent.right; anchors.rightMargin: 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26; height: 26; bare: true; glyph: "close"
                    ink: "#bcbcbc"; hint: "Remover " + pill.text
                    onClicked: presets.remove(pill.modelData)
                }
            }
        }
        GlassButton {
            visible: bar.paged; width: 30; height: 34; bare: true
            glyph: "up"; rotation: 90; enabled: bar.page < bar.last
            hint: "Próximos"; onClicked: bar.page++
        }
    }
}
