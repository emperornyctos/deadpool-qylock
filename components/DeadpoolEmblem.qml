import QtQuick

Item {
    id: root
    width: 112
    height: 112

    property color accentColor: "#E50914"
    property bool alertMode: false
    property real pulse: 0.0

    SequentialAnimation on pulse {
        loops: Animation.Infinite
        NumberAnimation { from: 0.0; to: 1.0; duration: 2200; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1.0; to: 0.0; duration: 2200; easing.type: Easing.InOutSine }
    }

    onPulseChanged: emblemCanvas.requestPaint()
    onAlertModeChanged: emblemCanvas.requestPaint()

    Canvas {
        id: emblemCanvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var cx = width / 2
            var cy = height / 2
            var r = width * 0.34

            // 1. Resplandor rojo ambiental pulsante
            var glowGrad = ctx.createRadialGradient(cx, cy, r * 0.5, cx, cy, r * (1.42 + pulse * 0.14))
            glowGrad.addColorStop(0, alertMode ? "rgba(255, 30, 56, 0.55)" : "rgba(229, 9, 20, 0.35)")
            glowGrad.addColorStop(1, "rgba(229, 9, 20, 0.0)")
            ctx.fillStyle = glowGrad
            ctx.beginPath()
            ctx.arc(cx, cy, r * 1.55, 0, Math.PI * 2)
            ctx.fill()

            // 2. Katanas cruzadas detrás del emblema
            function drawKatana(angleDeg) {
                ctx.save()
                ctx.translate(cx, cy)
                ctx.rotate(angleDeg * Math.PI / 180)

                // Hoja metálica
                var bladeGrad = ctx.createLinearGradient(-3, -r * 1.45, 3, r * 1.45)
                bladeGrad.addColorStop(0, "#E0E4EC")
                bladeGrad.addColorStop(0.5, "#7E8494")
                bladeGrad.addColorStop(1, "#2A2C34")
                ctx.fillStyle = bladeGrad
                ctx.beginPath()
                ctx.moveTo(-2.4, -r * 1.38)
                ctx.lineTo(0, -r * 1.52)
                ctx.lineTo(2.4, -r * 1.38)
                ctx.lineTo(2.2, r * 0.95)
                ctx.lineTo(-2.2, r * 0.95)
                ctx.closePath()
                ctx.fill()

                // Guarda (Tsuba)
                ctx.fillStyle = "#18181F"
                ctx.fillRect(-6, r * 0.92, 12, 3.2)

                // Empuñadura (Tsuka) con detalle rojo
                ctx.fillStyle = "#111116"
                ctx.fillRect(-2.8, r * 0.95, 5.6, r * 0.42)
                ctx.strokeStyle = root.accentColor
                ctx.lineWidth = 1.2
                for (var y = r * 1.02; y < r * 1.34; y += 5) {
                    ctx.beginPath()
                    ctx.moveTo(-2.5, y)
                    ctx.lineTo(2.5, y + 3)
                    ctx.stroke()
                }
                ctx.restore()
            }

            drawKatana(-38)
            drawKatana(38)

            // 3. Anillo exterior táctico negro
            ctx.beginPath()
            ctx.arc(cx, cy, r * 1.08, 0, Math.PI * 2)
            ctx.fillStyle = "#0B0B0F"
            ctx.fill()
            ctx.lineWidth = 2.2
            ctx.strokeStyle = alertMode ? "#FF3B4E" : "rgba(255, 255, 255, 0.16)"
            ctx.stroke()

            // 4. Base roja carmesí de la máscara
            var maskGrad = ctx.createRadialGradient(cx - r * 0.25, cy - r * 0.25, r * 0.1, cx, cy, r)
            maskGrad.addColorStop(0, "#FF263B")
            maskGrad.addColorStop(0.55, root.accentColor)
            maskGrad.addColorStop(1, "#7A040C")

            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.fillStyle = maskGrad
            ctx.fill()

            // 5. Franja negra central y parches de la máscara
            ctx.save()
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.clip()

            // Línea divisoria central
            ctx.fillStyle = "#0D0D12"
            ctx.fillRect(cx - r * 0.11, cy - r, r * 0.22, r * 2)

            // Parche negro izquierdo
            ctx.beginPath()
            ctx.ellipse(cx - r * 0.45, cy + r * 0.02, r * 0.34, r * 0.56, -0.18, 0, Math.PI * 2)
            ctx.fill()

            // Parche negro derecho
            ctx.beginPath()
            ctx.ellipse(cx + r * 0.45, cy + r * 0.02, r * 0.34, r * 0.56, 0.18, 0, Math.PI * 2)
            ctx.fill()

            // Ojo blanco izquierdo (expresivo/afilado)
            ctx.fillStyle = "#FFFFFF"
            ctx.beginPath()
            ctx.moveTo(cx - r * 0.68, cy - r * 0.16)
            ctx.quadraticCurveTo(cx - r * 0.45, cy - r * 0.06, cx - r * 0.24, cy + r * 0.08)
            ctx.quadraticCurveTo(cx - r * 0.48, cy + r * 0.18, cx - r * 0.68, cy - r * 0.16)
            ctx.closePath()
            ctx.fill()

            // Ojo blanco derecho
            ctx.beginPath()
            ctx.moveTo(cx + r * 0.68, cy - r * 0.16)
            ctx.quadraticCurveTo(cx + r * 0.45, cy - r * 0.06, cx + r * 0.24, cy + r * 0.08)
            ctx.quadraticCurveTo(cx + r * 0.48, cy + r * 0.18, cx + r * 0.68, cy - r * 0.16)
            ctx.closePath()
            ctx.fill()

            ctx.restore()

            // 6. Detalle de marcas de mira (HUD crosshair sutil)
            ctx.strokeStyle = "rgba(255, 30, 56, 0.65)"
            ctx.lineWidth = 1.5
            var tick = r * 1.18
            var tickLen = 6
            // Arriba, abajo, izquierda, derecha
            ctx.beginPath()
            ctx.moveTo(cx, cy - tick); ctx.lineTo(cx, cy - tick - tickLen)
            ctx.moveTo(cx, cy + tick); ctx.lineTo(cx, cy + tick + tickLen)
            ctx.moveTo(cx - tick, cy); ctx.lineTo(cx - tick - tickLen, cy)
            ctx.moveTo(cx + tick, cy); ctx.lineTo(cx + tick + tickLen, cy)
            ctx.stroke()
        }
    }
}
