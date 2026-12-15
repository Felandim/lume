import QtQuick

Item {
    id: cell
    required property int factor
    required property string label
    readonly property int limit: factor === 3600 ? 100 : 60
    readonly property int value: Math.floor(countdown.seconds/factor) % limit
    readonly property bool editable: !countdown.running && !countdown.paused
    width: 74; height: 150
    function update(n) {
        if (editable)
            countdown.configure(countdown.seconds + ((n+limit)%limit-value)*factor)
    }
    function commit() {
        if (field.activeFocus) field.focus = false
    }
    GlassButton {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 48; height: 32; glyph: "up"; bare: true
        ink: "#b5c5dd"; hint: "Aumentar " + cell.label
        enabled: cell.editable; opacity: enabled ? 1 : 0; autoRepeat: true
        onClicked: { cell.commit(); cell.update(cell.value+1) }
    }
    Rectangle {
        y: 35; width: parent.width; height: 76; radius: 17
        color: field.activeFocus ? "#225bf4db" : hover.hovered && cell.editable ? "#10ffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 160 } }
        HoverHandler { id: hover }
        TextInput {
            id: field
            objectName: cell.label
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            font { family: "Quicksand"; pixelSize: 57; weight: Font.Medium; letterSpacing: -2 }
            color: "#f6fbff"; selectionColor: "#446e82"
            selectedTextColor: "white"
            maximumLength: 2
            validator: IntValidator { bottom: 0; top: cell.limit-1 }
            enabled: cell.editable
            activeFocusOnTab: true
            Accessible.name: cell.label
            function displayValue() { text = ("0"+cell.value).slice(-2) }
            Component.onCompleted: displayValue()
            onActiveFocusChanged: {
                if (activeFocus) selectAll()
                else {
                    if (acceptableInput && text.length) cell.update(Number(text))
                    displayValue()
                    deselect()
                }
            }
            onAccepted: cell.commit()
            Keys.onEscapePressed: { displayValue(); cell.commit() }
            Keys.onUpPressed: { cell.commit(); cell.update(cell.value+1) }
            Keys.onDownPressed: { cell.commit(); cell.update(cell.value-1) }
            TapHandler { onTapped: { field.forceActiveFocus(); field.selectAll() } }
            WheelHandler {
                onWheel: event => {
                    cell.commit()
                    cell.update(cell.value+(event.angleDelta.y > 0 ? 1 : -1))
                }
            }
        }
    }
    onValueChanged: if (!field.activeFocus) field.displayValue()
    GlassButton {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 116; width: 48; height: 32; rotation: 180; glyph: "up"; bare: true
        ink: "#b5c5dd"; hint: "Diminuir " + cell.label
        enabled: cell.editable; opacity: enabled ? 1 : 0; autoRepeat: true
        onClicked: { cell.commit(); cell.update(cell.value-1) }
    }
}
