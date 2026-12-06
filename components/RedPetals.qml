import QtQuick

Canvas {
    id: petalCanvas
    anchors.fill: parent
    antialiasing: true

    property int petalCount: 34
    property real windSpeed: 0.65
    property real fallSpeed: 1.0
    property var petals: []

    readonly property var palette: [
        { c1: "#FF2A42", c2: "#99040C" },
        { c1: "#E50914", c2: "#6B0208" },
        { c1: "#FF4D5E", c2: "#B30712" },
        { c1: "#B80712", c2: "#4A0106" }
    ]

    function createPetal(randomY) {
        var col = palette[Math.floor(Math.random() * palette.length)]
        var depth = 0.45 + Math.random() * 0.55
        return {
            x: Math.random() * (width + 180) - 90,
            y: randomY ? Math.random() * height : -24 - Math.random() * 120,
            size: (6 + Math.random() * 8) * depth,
            vy: (0.75 + Math.random() * 1.35) * depth * fallSpeed,
            vx: (0.25 + Math.random() * 0.75) * windSpeed,
            rot: Math.random() * Math.PI * 2,
            vrot: (Math.random() - 0.5) * 0.045,
            flip: Math.random() * Math.PI * 2,
            vflip: 0.025 + Math.random() * 0.04,
            swayPhase: Math.random() * Math.PI * 2,
            swaySpeed: 0.015 + Math.random() * 0.02,
            swayAmp: 0.35 + Math.random() * 0.85,
            alpha: (0.35 + Math.random() * 0.5) * depth,
            c1: col.c1,
            c2: col.c2
        }
    }

    function initPetals() {
        var list = []
        for (var i = 0; i < petalCount; i++) {
            list.push(createPetal(true))
        }
        petals = list
    }

    onWidthChanged: if (width > 0 && height > 0 && petals.length === 0) initPetals()
    onHeightChanged: if (width > 0 && height > 0 && petals.length === 0) initPetals()
    Component.onCompleted: if (width > 0 && height > 0) initPetals()

    Timer {
        interval: 16
        running: petalCanvas.visible
        repeat: true
        onTriggered: {
            if (petals.length === 0) return
            for (var i = 0; i < petals.length; i++) {
                var p = petals[i]
                p.swayPhase += p.swaySpeed
                p.x += p.vx + Math.sin(p.swayPhase) * p.swayAmp
                p.y += p.vy
                p.rot += p.vrot
                p.flip += p.vflip

                if (p.y > height + 30 || p.x > width + 60) {
                    petals[i] = createPetal(false)
                }
            }
            petalCanvas.requestPaint()
        }
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        for (var i = 0; i < petals.length; i++) {
            var p = petals[i]
            var s = p.size

            ctx.save()
            ctx.translate(p.x, p.y)
            ctx.rotate(p.rot)
            ctx.scale(1.0, Math.max(0.22, Math.abs(Math.cos(p.flip))))
            ctx.globalAlpha = p.alpha

            var grad = ctx.createLinearGradient(-s, -s, s, s)
            grad.addColorStop(0.0, p.c1)
            grad.addColorStop(1.0, p.c2)
            ctx.fillStyle = grad

            ctx.beginPath()
            ctx.moveTo(0, -s)
            ctx.bezierCurveTo(s * 0.85, -s * 0.65, s * 0.92, s * 0.45, 0, s)
            ctx.bezierCurveTo(-s * 0.78, s * 0.45, -s * 0.72, -s * 0.55, 0, -s)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }
}
