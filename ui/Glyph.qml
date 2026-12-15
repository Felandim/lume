import QtQuick

Canvas {
    id: icon
    required property string name
    property color ink: "white"
    width: 20; height: width
    onInkChanged: requestPaint()
    onNameChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        c.scale(width/24,height/24)
        c.strokeStyle = ink
        c.fillStyle = ink
        c.lineWidth = 1.9
        c.lineCap = "round"
        c.lineJoin = "round"
        function path(p) {
            c.beginPath()
            c.moveTo(p[0],p[1])
            for(let i=2;i<p.length;i+=2) c.lineTo(p[i],p[i+1])
            c.stroke()
        }
        switch(name) {
        case "plus": path([4,12,20,12]); path([12,4,12,20]); break
        case "maximize": path([4,4,20,4,20,20,4,20,4,4]); break
        case "restore": path([4,8,16,8,16,20,4,20,4,8]); path([8,5,8,4,20,4,20,16,19,16]); break
        case "close": path([5,5,19,19]); path([5,19,19,5]); break
        case "min": path([5,12,19,12]); break
        case "up": path([5,15,12,8,19,15]); break
        case "pin":
            c.translate(12,12); c.rotate(0.65); c.translate(-12,-12)
            path([6,3,18,3]); path([8,3,8,10,5,13,5,14,19,14,19,13,16,10,16,3])
            path([12,14,12,22]); break
        case "reset":
            c.beginPath(); c.arc(12,12,8,-2.4,2.8); c.stroke()
            path([6,3,6,8,11,8]); break
        case "play": path([6,4,19,12,6,20,6,4]); c.fill(); break
        case "pause": c.lineWidth=4; path([8,5,8,19]); path([16,5,16,19]); break
        case "bell":
            c.beginPath(); c.moveTo(4,17); c.lineTo(20,17)
            c.bezierCurveTo(16,12,21,4,12,4)
            c.bezierCurveTo(3,4,8,12,4,17); c.stroke()
            path([11,20,13,20]); break
        }
    }
}
