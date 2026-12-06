import QtQuick

Canvas {
    id: iconCanvas
    width: 18
    height: 18
    antialiasing: true

    property string iconName: "power" // power, reboot, suspend, eye, eyeOff, user, lock, session
    property color iconColor: "#F5F5F7"

    onIconNameChanged: requestPaint()
    onIconColorChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.strokeStyle = iconColor
        ctx.fillStyle = iconColor
        ctx.lineWidth = 1.8
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        var w = width
        var h = height
        var cx = w / 2
        var cy = h / 2

        if (iconName === "power") {
            ctx.beginPath()
            ctx.arc(cx, cy + 1, w * 0.34, -Math.PI * 0.28, Math.PI * 1.28, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx, h * 0.14)
            ctx.lineTo(cx, cy)
            ctx.stroke()
        } else if (iconName === "reboot") {
            ctx.beginPath()
            ctx.arc(cx, cy, w * 0.34, Math.PI * 0.2, Math.PI * 1.85, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(w * 0.72, h * 0.18)
            ctx.lineTo(w * 0.84, h * 0.34)
            ctx.lineTo(w * 0.64, h * 0.36)
            ctx.stroke()
        } else if (iconName === "suspend") {
            ctx.beginPath()
            ctx.arc(cx, cy, w * 0.35, 0.35 * Math.PI, 1.65 * Math.PI, false)
            ctx.quadraticCurveTo(cx - w * 0.05, cy, cx + w * 0.14, cy + h * 0.31)
            ctx.stroke()
        } else if (iconName === "eye" || iconName === "eyeOff") {
            ctx.beginPath()
            ctx.moveTo(w * 0.1, cy)
            ctx.quadraticCurveTo(cx, h * 0.16, w * 0.9, cy)
            ctx.quadraticCurveTo(cx, h * 0.84, w * 0.1, cy)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(cx, cy, w * 0.13, 0, Math.PI * 2)
            ctx.stroke()
            if (iconName === "eyeOff") {
                ctx.beginPath()
                ctx.moveTo(w * 0.18, h * 0.82)
                ctx.lineTo(w * 0.82, h * 0.18)
                ctx.stroke()
            }
        } else if (iconName === "user") {
            ctx.beginPath()
            ctx.arc(cx, h * 0.33, w * 0.19, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(cx, h * 0.92, w * 0.36, Math.PI * 1.15, Math.PI * 1.85, false)
            ctx.stroke()
        } else if (iconName === "lock") {
            ctx.beginPath()
            ctx.roundedRect(w * 0.22, h * 0.45, w * 0.56, h * 0.42, 3, 3)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(cx, h * 0.44, w * 0.18, Math.PI, 0, false)
            ctx.stroke()
        } else if (iconName === "session") {
            ctx.beginPath()
            ctx.roundedRect(w * 0.14, h * 0.18, w * 0.72, h * 0.52, 2.5, 2.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(w * 0.34, h * 0.84)
            ctx.lineTo(w * 0.66, h * 0.84)
            ctx.moveTo(cx, h * 0.70)
            ctx.lineTo(cx, h * 0.84)
            ctx.stroke()
        }
    }
}
