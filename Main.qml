import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtMultimedia
import "components"

Item {
    id: root
    width: 1920
    height: 1080

    readonly property color accentColor: config.AccentColor || "#E50914"
    readonly property color accentGlow: config.AccentGlow || "#FF1E38"
    readonly property color cardBgColor: config.CardBackground || "#B30D0D12"
    readonly property color textPrimary: config.TextPrimary || "#F5F5F7"
    readonly property color textMuted: config.TextMuted || "#9A9AA6"
    readonly property real glassBlur: config.GlassBlur !== undefined ? parseFloat(config.GlassBlur) : 0.78
    readonly property int glassRadius: config.GlassRadius !== undefined ? parseInt(config.GlassRadius) : 0
    readonly property bool showScanlines: config.ShowScanlines !== "false"
    readonly property bool showHudCorners: config.ShowHudCorners !== "false"
    readonly property bool showPetals: config.ShowPetals !== "false"
    readonly property int petalCount: config.PetalCount !== undefined ? parseInt(config.PetalCount) : 34
    readonly property string mainFont: config.FontFamily || "Inter"
    readonly property var enLocale: Qt.locale("en_US")

    property bool videoFailed: false
    property bool loginFailedState: false
    property bool showPassword: false
    property int currentUserIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0

    function formattedDate(dateObj) {
        return dateObj.toLocaleDateString(enLocale, config.DateFormat || "dddd, MMMM dd").toLowerCase()
    }

    Item {
        id: backgroundLayer
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#1A0407" }
                GradientStop { position: 0.45; color: "#0A0A0E" }
                GradientStop { position: 1.0; color: "#050507" }
            }
        }

        Image {
            id: fallbackWallpaper
            anchors.fill: parent
            source: Qt.resolvedUrl(config.FallbackImage || "assets/fallback.jpg")
            fillMode: Image.PreserveAspectCrop
            visible: videoFailed && status === Image.Ready
        }

        MediaPlayer {
            id: bgPlayer
            source: Qt.resolvedUrl(config.BackgroundVideo || "assets/deadpool_live.mp4")
            loops: MediaPlayer.Infinite
            audioOutput: AudioOutput { muted: true }
            videoOutput: bgVideoOutput
            onErrorOccurred: (error, errorString) => {
                videoFailed = true
            }
            Component.onCompleted: play()
        }

        VideoOutput {
            id: bgVideoOutput
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectCrop
            visible: !videoFailed
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#AA050508" }
                GradientStop { position: 0.35; color: "#33050508" }
                GradientStop { position: 0.70; color: "#44050508" }
                GradientStop { position: 1.0; color: "#CC050508" }
            }
        }

        Canvas {
            anchors.fill: parent
            opacity: 0.55
            onPaint: {
                var ctx = getContext("2d")
                var g1 = ctx.createRadialGradient(width * 0.15, height * 0.85, 20, width * 0.15, height * 0.85, width * 0.5)
                g1.addColorStop(0, "rgba(229, 9, 20, 0.28)")
                g1.addColorStop(1, "rgba(0, 0, 0, 0)")
                ctx.fillStyle = g1
                ctx.fillRect(0, 0, width, height)

                if (root.showScanlines) {
                    ctx.fillStyle = "rgba(0, 0, 0, 0.16)"
                    for (var y = 0; y < height; y += 4) {
                        ctx.fillRect(0, y, width, 1)
                    }
                }
            }
        }

        RedPetals {
            visible: root.showPetals
            petalCount: root.petalCount
            windSpeed: 0.65
            fallSpeed: 0.95
        }
    }

    Column {
        id: clockSection
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.085
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            Text {
                id: clockText
                text: Qt.formatTime(new Date(), config.TimeFormat || "HH:mm")
                color: textPrimary
                font.family: mainFont
                font.pixelSize: Math.max(76, Math.min(112, root.height * 0.10))
                font.weight: Font.Bold
                font.letterSpacing: -2
                style: Text.Raised
                styleColor: "#66000000"
            }

            Rectangle {
                width: 44
                height: 28
                radius: 0
                color: "#33E50914"
                border.color: accentColor
                border.width: 1
                anchors.bottom: clockText.bottom
                anchors.bottomMargin: 20

                Text {
                    id: secondsText
                    anchors.centerIn: parent
                    text: Qt.formatTime(new Date(), "ss")
                    color: accentGlow
                    font.family: mainFont
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }
            }
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: formattedDate(new Date())
            color: "#D0D0DC"
            font.family: mainFont
            font.pixelSize: 18
            font.weight: Font.Medium
            font.letterSpacing: 0.6
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var now = new Date()
            clockText.text = Qt.formatTime(now, config.TimeFormat || "HH:mm")
            secondsText.text = Qt.formatTime(now, "ss")
            dateText.text = formattedDate(now)
        }
    }

    Item {
        id: loginCardWrapper
        width: 400
        height: loginFailedState ? 344 : 324
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 54

        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        opacity: 0
        scale: 0.96
        Component.onCompleted: entranceAnim.start()

        ParallelAnimation {
            id: entranceAnim
            NumberAnimation { target: loginCardWrapper; property: "opacity"; to: 1.0; duration: 600; easing.type: Easing.OutCubic }
            NumberAnimation { target: loginCardWrapper; property: "scale"; to: 1.0; duration: 600; easing.type: Easing.OutCubic }
        }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: loginCard; property: "x"; to: -14; duration: 55 }
            NumberAnimation { target: loginCard; property: "x"; to: 14; duration: 55 }
            NumberAnimation { target: loginCard; property: "x"; to: -10; duration: 55 }
            NumberAnimation { target: loginCard; property: "x"; to: 10; duration: 55 }
            NumberAnimation { target: loginCard; property: "x"; to: -5; duration: 50 }
            NumberAnimation { target: loginCard; property: "x"; to: 0; duration: 50 }
        }

        Item {
            id: loginCard
            width: parent.width
            height: parent.height
            x: 0
            y: 0

            ShaderEffectSource {
                id: cardBlurSource
                sourceItem: backgroundLayer
                sourceRect: Qt.rect(
                    loginCardWrapper.x + loginCard.x,
                    loginCardWrapper.y + loginCard.y,
                    loginCard.width,
                    loginCard.height
                )
                live: true
                visible: false
            }

            Rectangle {
                id: cardMask
                anchors.fill: parent
                radius: glassRadius
                visible: false
                layer.enabled: glassRadius > 0
            }

            MultiEffect {
                anchors.fill: parent
                source: cardBlurSource
                blurEnabled: true
                blurMax: 64
                blur: glassBlur
                saturation: 0.15
                brightness: -0.18
                maskEnabled: glassRadius > 0
                maskSource: cardMask
            }

            Rectangle {
                anchors.fill: parent
                radius: glassRadius
                color: cardBgColor
                border.width: 1.2
                border.color: loginFailedState ? accentGlow : "#28FFFFFF"

                Behavior on border.color { ColorAnimation { duration: 250 } }

                Rectangle {
                    width: parent.width * 0.56
                    height: 2
                    radius: 0
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: accentGlow }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }
            }

            Canvas {
                anchors.fill: parent
                anchors.margins: -6
                visible: root.showHudCorners
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.strokeStyle = root.accentColor
                    ctx.lineWidth = 2
                    var l = 16
                    var w = width
                    var h = height

                    ctx.beginPath()
                    ctx.moveTo(0, l); ctx.lineTo(0, 0); ctx.lineTo(l, 0)
                    ctx.moveTo(w - l, 0); ctx.lineTo(w, 0); ctx.lineTo(w, l)
                    ctx.moveTo(0, h - l); ctx.lineTo(0, h); ctx.lineTo(l, h)
                    ctx.moveTo(w - l, h); ctx.lineTo(w, h); ctx.lineTo(w, h - l)
                    ctx.stroke()
                }
            }

            Item {
                id: logoContainer
                width: 96
                height: 96
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 2

                Canvas {
                    anchors.centerIn: parent
                    width: parent.width + 44
                    height: parent.height + 44
                    onPaint: {
                        var ctx = getContext("2d")
                        var cx = width / 2
                        var cy = height / 2
                        var g = ctx.createRadialGradient(cx, cy, 12, cx, cy, width * 0.5)
                        g.addColorStop(0, loginFailedState ? "rgba(255, 30, 56, 0.55)" : "rgba(229, 9, 20, 0.38)")
                        g.addColorStop(1, "rgba(229, 9, 20, 0.0)")
                        ctx.fillStyle = g
                        ctx.fillRect(0, 0, width, height)
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 0
                    color: "#EB0B0B10"
                    border.width: 1.5
                    border.color: loginFailedState ? accentGlow : accentColor
                    clip: true

                    Behavior on border.color { ColorAnimation { duration: 220 } }

                    AnimatedImage {
                        id: logoGif
                        anchors.fill: parent
                        anchors.margins: 2
                        source: Qt.resolvedUrl(config.LogoGif || "assets/logo.gif")
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        playing: true
                        cache: false
                    }
                }

                Rectangle {
                    width: 24
                    height: 2
                    radius: 0
                    color: accentGlow
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Rectangle {
                    width: 24
                    height: 2
                    radius: 0
                    color: accentGlow
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.topMargin: 64
                anchors.bottomMargin: 24
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                spacing: 14

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: userField.text.length > 0 ? userField.text.toLowerCase() : "user"
                    color: textPrimary
                    font.family: mainFont
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.letterSpacing: 1.4
                }

                Text {
                    Layout.fillWidth: true
                    visible: loginFailedState
                    horizontalAlignment: Text.AlignHCenter
                    text: "incorrect password"
                    color: "#FF5C6C"
                    font.family: mainFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 46
                    radius: 0
                    color: "#22FFFFFF"
                    border.width: userField.activeFocus ? 1.5 : 1
                    border.color: userField.activeFocus ? accentGlow : "#26FFFFFF"

                    Behavior on border.color { ColorAnimation { duration: 180 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 10
                        spacing: 10

                        VectorIcon {
                            iconName: "user"
                            iconColor: userField.activeFocus ? accentGlow : textMuted
                        }

                        TextField {
                            id: userField
                            Layout.fillWidth: true
                            text: userModel.lastUser
                            placeholderText: "username"
                            placeholderTextColor: "#70FFFFFF"
                            color: textPrimary
                            font.family: mainFont
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            background: Item {}
                            selectByMouse: true
                            onAccepted: passwordField.forceActiveFocus()
                        }

                        Rectangle {
                            visible: userModel.count > 1
                            width: 28; height: 28; radius: 0
                            color: cycleUserMouse.containsMouse ? "#33E50914" : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "⇄"
                                color: textMuted
                                font.pixelSize: 14
                            }
                            MouseArea {
                                id: cycleUserMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    currentUserIndex = (currentUserIndex + 1) % userModel.count
                                    userField.text = userModel.data(userModel.index(currentUserIndex, 0), Qt.UserRole + 1)
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 46
                    radius: 0
                    color: "#22FFFFFF"
                    border.width: passwordField.activeFocus ? 1.5 : 1
                    border.color: loginFailedState ? accentGlow : (passwordField.activeFocus ? accentGlow : "#26FFFFFF")

                    Behavior on border.color { ColorAnimation { duration: 180 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 10
                        spacing: 10

                        VectorIcon {
                            iconName: "lock"
                            iconColor: passwordField.activeFocus ? accentGlow : textMuted
                        }

                        TextField {
                            id: passwordField
                            Layout.fillWidth: true
                            placeholderText: "password"
                            placeholderTextColor: "#70FFFFFF"
                            color: textPrimary
                            font.family: mainFont
                            font.pixelSize: 14
                            echoMode: showPassword ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "●"
                            focus: true
                            background: Item {}
                            onTextChanged: {
                                if (loginFailedState) loginFailedState = false
                            }
                            onAccepted: attemptLogin()
                        }

                        Rectangle {
                            width: 30; height: 30; radius: 0
                            color: eyeMouse.containsMouse ? "#26FFFFFF" : "transparent"
                            VectorIcon {
                                anchors.centerIn: parent
                                iconName: showPassword ? "eyeOff" : "eye"
                                iconColor: eyeMouse.containsMouse ? textPrimary : textMuted
                            }
                            MouseArea {
                                id: eyeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: showPassword = !showPassword
                            }
                        }
                    }
                }

                Rectangle {
                    id: loginButton
                    Layout.fillWidth: true
                    height: 46
                    radius: 0
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: loginMouse.pressed ? "#99060E" : (loginMouse.containsMouse ? "#FF1E38" : accentColor) }
                        GradientStop { position: 1.0; color: loginMouse.pressed ? "#73040A" : (loginMouse.containsMouse ? "#C80815" : "#9E0610") }
                    }

                    scale: loginMouse.pressed ? 0.98 : 1.0
                    Behavior on scale { NumberAnimation { duration: 100 } }

                    Text {
                        anchors.centerIn: parent
                        text: "log in"
                        color: "#FFFFFF"
                        font.family: mainFont
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        font.letterSpacing: 1.4
                    }

                    MouseArea {
                        id: loginMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: attemptLogin()
                    }
                }
            }
        }
    }

    RedPetals {
        visible: root.showPetals
        petalCount: 10
        windSpeed: 0.9
        fallSpeed: 1.25
        opacity: 0.72
        z: 5
    }

    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        z: 10

        Rectangle {
            height: 42
            width: Math.max(195, sessionCombo.implicitWidth + 46)
            radius: 0
            color: "#AA0D0D12"
            border.color: "#26FFFFFF"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                VectorIcon {
                    iconName: "session"
                    iconColor: accentGlow
                }

                ComboBox {
                    id: sessionCombo
                    Layout.fillWidth: true
                    model: sessionModel
                    textRole: "name"
                    currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

                    background: Item {}
                    contentItem: Text {
                        text: (sessionCombo.displayText || "").toLowerCase()
                        color: textPrimary
                        font.family: mainFont
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    indicator: Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "▾"
                        color: textMuted
                        font.pixelSize: 12
                    }
                    popup: Popup {
                        y: -height - 8
                        width: Math.max(sessionCombo.width + 30, 210)
                        padding: 6
                        background: Rectangle {
                            color: "#EB0E0E14"
                            radius: 0
                            border.color: accentColor
                            border.width: 1
                        }
                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: sessionCombo.popup.visible ? sessionCombo.delegateModel : null
                        }
                    }
                    delegate: ItemDelegate {
                        width: ListView.view.width
                        height: 34
                        highlighted: sessionCombo.highlightedIndex === index
                        background: Rectangle {
                            radius: 0
                            color: parent.highlighted ? "#44E50914" : "transparent"
                        }
                        contentItem: Text {
                            text: (model.name || "").toLowerCase()
                            color: textPrimary
                            font.family: mainFont
                            font.pixelSize: 13
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: 8
                        }
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            height: 44
            width: powerRow.implicitWidth + 24
            radius: 0
            color: "#AA0D0D12"
            border.color: "#26FFFFFF"
            border.width: 1

            Row {
                id: powerRow
                anchors.centerIn: parent
                spacing: 10

                PowerButton {
                    visible: sddm.canSuspend
                    iconName: "suspend"
                    label: "suspend"
                    onTriggered: sddm.suspend()
                }

                PowerButton {
                    visible: sddm.canReboot
                    iconName: "reboot"
                    label: "reboot"
                    onTriggered: sddm.reboot()
                }

                PowerButton {
                    visible: sddm.canPowerOff
                    iconName: "power"
                    label: "shutdown"
                    danger: true
                    onTriggered: sddm.powerOff()
                }
            }
        }
    }

    component PowerButton: Rectangle {
        id: powerBtn
        property string iconName: "power"
        property string label: ""
        property bool danger: false
        signal triggered()

        height: 32
        width: btnContent.implicitWidth + 18
        radius: 0
        color: btnMouse.containsMouse ? (powerBtn.danger ? "#55E50914" : "#26FFFFFF") : "transparent"
        border.width: btnMouse.containsMouse ? 1 : 0
        border.color: powerBtn.danger ? accentGlow : "#38FFFFFF"

        Behavior on color { ColorAnimation { duration: 150 } }

        Row {
            id: btnContent
            anchors.centerIn: parent
            spacing: 6

            VectorIcon {
                iconName: powerBtn.iconName
                iconColor: btnMouse.containsMouse ? (powerBtn.danger ? accentGlow : textPrimary) : textMuted
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: powerBtn.label
                color: btnMouse.containsMouse ? textPrimary : textMuted
                font.family: mainFont
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: powerBtn.triggered()
        }
    }

    function attemptLogin() {
        if (userField.text.length === 0) return
        sddm.login(userField.text, passwordField.text, sessionCombo.currentIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            loginFailedState = true
            passwordField.text = ""
            passwordField.forceActiveFocus()
            shakeAnim.restart()
        }
        function onLoginSucceeded() {
            loginFailedState = false
        }
    }
}
