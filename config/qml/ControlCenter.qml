import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    width: 376
    height: mainLayout.implicitHeight + 32
    radius: 20
    antialiasing: true
    color: "#D61C1C1E"
    border.width: 1
    border.color: "#1AFFFFFF"

    property string currentPage: "main"
    property string pendingSsid: ""
    property bool showPassword: false

    Connections {
        target: backend
        function onPanelOpened() {
            root.currentPage = "main"
            root.pendingSsid = ""
            root.opacity = 1
            root.scale = 1.0
        }
    }

    opacity: 0
    scale: 0.96
    Component.onCompleted: {
        opacity = 1
        scale = 1.0
    }
    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on scale { SpringAnimation { spring: 4.5; damping: 0.35 } }
    Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    Keys.onEscapePressed: {
        if (root.currentPage !== "main") {
            root.currentPage = "main"
        } else {
            backend.closeWindow()
        }
    }

    Item {
        id: mainLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 16
        implicitHeight: currentPage === "main" ? mainCol.implicitHeight : (currentPage === "wifi" ? wifiCol.implicitHeight : btCol.implicitHeight)

        // ==================== PÁGINA PRINCIPAL ====================
        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 12
            visible: opacity > 0.01
            opacity: root.currentPage === "main" ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            // 1. Cabecera minimalista
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Centro de Acción"
                    color: "#F8FAFC"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }

                Rectangle {
                    visible: backend.batteryText !== ""
                    radius: 999
                    color: "#0FFFFFFF"
                    border.width: 1
                    border.color: "#1FFFFFFF"
                    implicitHeight: 28
                    implicitWidth: batLbl.implicitWidth + 16

                    Text {
                        id: batLbl
                        anchors.centerIn: parent
                        text: backend.batteryText
                        color: "#F8FAFC"
                        font.family: "FontAwesome, Inter"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                HeaderIconBtn {
                    iconText: ""
                    onClicked: backend.openDisplays()
                }

                HeaderIconBtn {
                    iconText: ""
                    iconColor: "#FB7185"
                    onClicked: backend.openPower()
                }
            }

            // 2. Cuadrícula 2x2
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 8
                rowSpacing: 8

                QuickTile {
                    Layout.fillWidth: true
                    iconText: ""
                    titleText: "Wi-Fi"
                    subText: backend.wifiSub
                    active: backend.wifiOn
                    hasArrow: true
                    onToggled: backend.toggleWifi()
                    onArrowClicked: {
                        backend.refreshWifi(false)
                        root.currentPage = "wifi"
                    }
                }

                QuickTile {
                    Layout.fillWidth: true
                    iconText: ""
                    titleText: "Bluetooth"
                    subText: backend.btSub
                    active: backend.btOn
                    hasArrow: true
                    onToggled: backend.toggleBt()
                    onArrowClicked: {
                        backend.refreshBt()
                        root.currentPage = "bt"
                    }
                }

                QuickTile {
                    Layout.fillWidth: true
                    iconText: ""
                    titleText: "Modo Avión"
                    subText: backend.airOn ? "Activado" : "Desactivado"
                    active: backend.airOn
                    onToggled: backend.toggleAir()
                }

                QuickTile {
                    Layout.fillWidth: true
                    iconText: ""
                    titleText: "Luz Nocturna"
                    subText: backend.nightOn ? "4200K" : "Desactivada"
                    active: backend.nightOn
                    onToggled: backend.toggleNight()
                }
            }

            // 3. Sliders cápsula unificados
            Rectangle {
                Layout.fillWidth: true
                radius: 16
                color: "#0FFFFFFF"
                border.width: 1
                border.color: "#1FFFFFFF"
                implicitHeight: slidersCol.implicitHeight + 24

                ColumnLayout {
                    id: slidersCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    CapsuleSlider {
                        Layout.fillWidth: true
                        iconText: backend.muted ? "" : ""
                        value: backend.volume
                        minVal: 0
                        maxVal: 100
                        onIconClicked: backend.toggleMute()
                        onMovedValue: function(v) { backend.setVolume(v) }
                    }

                    CapsuleSlider {
                        Layout.fillWidth: true
                        visible: backend.hasBrightness
                        iconText: ""
                        value: backend.brightness
                        minVal: 5
                        maxVal: 100
                        onMovedValue: function(v) { backend.setBrightness(v) }
                    }
                }
            }

            // 4. Control Segmentado de Perfiles de Energía
            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: 999
                color: "#0FFFFFFF"
                border.width: 1
                border.color: "#1FFFFFFF"

                property var keys: ["power-saver", "balanced", "performance"]
                property var labels: ["Ahorro", "Equilibrado", "Rendimiento"]
                property int activeIdx: Math.max(0, keys.indexOf(backend.powerProfile))

                Rectangle {
                    y: 3
                    height: parent.height - 6
                    width: (parent.width - 6) / 3
                    x: 3 + parent.activeIdx * width
                    radius: 999
                    color: "#E4E4E7"
                    Behavior on x { SpringAnimation { spring: 4.5; damping: 0.35 } }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 0

                    Repeater {
                        model: 3
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                                anchors.centerIn: parent
                                text: parent.parent.parent.labels[index]
                                color: parent.parent.parent.activeIdx === index ? "#1C1C1E" : "#A1A1AA"
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.setPowerProfile(parent.parent.parent.keys[index])
                            }
                        }
                    }
                }
            }

            // 5. Notificaciones recientes (oculta si está vacía)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                visible: backend.notifications.length > 0

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Notificaciones"
                        color: "#A1A1AA"
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                    }
                    Text {
                        text: "Limpiar"
                        color: "#E4E4E7"
                        font.family: "Inter"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.clearNotifications()
                        }
                    }
                }

                Repeater {
                    model: backend.notifications
                    Rectangle {
                        Layout.fillWidth: true
                        radius: 12
                        color: "#0FFFFFFF"
                        border.width: 1
                        border.color: "#1FFFFFFF"
                        implicitHeight: nCol.implicitHeight + 14

                        Rectangle {
                            width: 3
                            height: parent.height - 12
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            radius: 2
                            color: "#E4E4E7"
                        }

                        ColumnLayout {
                            id: nCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 16
                            anchors.rightMargin: 10
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: modelData.title
                                color: "#F8FAFC"
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: modelData.body !== ""
                                text: modelData.body
                                color: "#A1A1AA"
                                font.family: "Inter"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        // ==================== SUB-VISTA WI-FI ====================
        ColumnLayout {
            id: wifiCol
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 10
            visible: opacity > 0.01
            opacity: root.currentPage === "wifi" ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                HeaderIconBtn {
                    iconText: ""
                    onClicked: {
                        root.pendingSsid = ""
                        root.currentPage = "main"
                    }
                }
                Text {
                    text: "Wi-Fi"
                    color: "#F8FAFC"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }
                HeaderIconBtn {
                    iconText: ""
                    onClicked: backend.refreshWifi(true)
                }
                SwitchPill {
                    checked: backend.wifiOn
                    onToggled: backend.toggleWifi()
                }
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(240, Math.max(44, wifiListCol.implicitHeight))
                clip: true

                ColumnLayout {
                    id: wifiListCol
                    width: wifiCol.width
                    spacing: 6

                    Text {
                        visible: !backend.wifiOn
                        text: "Wi-Fi desactivado"
                        color: "#A1A1AA"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }

                    Repeater {
                        model: backend.wifiOn ? backend.wifiList : []
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Rectangle {
                                Layout.fillWidth: true
                                height: 38
                                radius: 12
                                color: modelData.inUse ? "#29FFFFFF" : (netMouse.containsMouse ? "#1CFFFFFF" : "#0FFFFFFF")
                                border.width: 1
                                border.color: modelData.inUse ? "#E4E4E7" : "#1FFFFFFF"
                                scale: netMouse.pressed ? 0.98 : 1.0
                                Behavior on color { ColorAnimation { duration: 150 } }
                                Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    Text {
                                        text: (modelData.inUse ? "✔  " : "  ") + modelData.ssid
                                        color: "#F8FAFC"
                                        font.family: "FontAwesome, Inter"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: (modelData.inUse ? "Conectado" : (modelData.saved ? "Guardada" : modelData.signal + "%")) + (modelData.locked ? " " : "")
                                        color: modelData.inUse ? "#D4D4D8" : "#A1A1AA"
                                        font.family: "FontAwesome, Inter"
                                        font.pixelSize: 11
                                    }
                                }

                                MouseArea {
                                    id: netMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData.saved || !modelData.locked) {
                                            root.pendingSsid = ""
                                            backend.connectWifi(modelData.ssid, "")
                                        } else {
                                            root.pendingSsid = modelData.ssid
                                            passField.text = ""
                                            passField.forceActiveFocus()
                                        }
                                    }
                                }
                            }

                            HeaderIconBtn {
                                visible: modelData.inUse
                                iconText: ""
                                iconColor: "#FB7185"
                                onClicked: backend.disconnectWifi(modelData.ssid)
                            }
                            HeaderIconBtn {
                                visible: !modelData.inUse && modelData.saved
                                iconText: ""
                                onClicked: backend.forgetWifi(modelData.ssid)
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: root.pendingSsid !== ""
                radius: 16
                color: "#0FFFFFFF"
                border.width: 1
                border.color: "#E4E4E7"
                implicitHeight: authCol.implicitHeight + 20

                ColumnLayout {
                    id: authCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Text {
                        text: "Contraseña para «" + root.pendingSsid + "»"
                        color: "#F8FAFC"
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            Layout.fillWidth: true
                            height: 34
                            radius: 12
                            color: "#CC09090B"
                            border.width: 1
                            border.color: passField.activeFocus ? "#E4E4E7" : "#1FFFFFFF"

                            TextInput {
                                id: passField
                                anchors.fill: parent
                                anchors.margins: 8
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                                color: "#F8FAFC"
                                font.family: "Inter"
                                font.pixelSize: 12
                                onAccepted: {
                                    if (text.length > 0) {
                                        var s = root.pendingSsid
                                        root.pendingSsid = ""
                                        backend.connectWifi(s, text)
                                    }
                                }
                            }
                        }
                        HeaderIconBtn {
                            iconText: ""
                            onClicked: root.showPassword = !root.showPassword
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        ActionPillBtn {
                            Layout.fillWidth: true
                            labelText: "Cancelar"
                            onClicked: root.pendingSsid = ""
                        }
                        ActionPillBtn {
                            Layout.fillWidth: true
                            labelText: "Conectar"
                            primary: true
                            onClicked: {
                                if (passField.text.length > 0) {
                                    var s = root.pendingSsid
                                    root.pendingSsid = ""
                                    backend.connectWifi(s, passField.text)
                                }
                            }
                        }
                    }
                }
            }

            Text {
                visible: backend.wifiStatus !== ""
                text: backend.wifiStatus
                color: "#D4D4D8"
                font.family: "Inter"
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            ActionPillBtn {
                Layout.fillWidth: true
                labelText: "  Configuración avanzada de red"
                onClicked: backend.openWifiAdvanced()
            }
        }

        // ==================== SUB-VISTA BLUETOOTH ====================
        ColumnLayout {
            id: btCol
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 10
            visible: opacity > 0.01
            opacity: root.currentPage === "bt" ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                HeaderIconBtn {
                    iconText: ""
                    onClicked: root.currentPage = "main"
                }
                Text {
                    text: "Bluetooth"
                    color: "#F8FAFC"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }
                SwitchPill {
                    checked: backend.btOn
                    onToggled: backend.toggleBt()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    visible: !backend.btOn
                    text: "Bluetooth apagado"
                    color: "#A1A1AA"
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                Text {
                    visible: backend.btOn && backend.btList.length === 0
                    text: "Sin dispositivos vinculados"
                    color: "#A1A1AA"
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                Repeater {
                    model: backend.btOn ? backend.btList : []
                    Rectangle {
                        Layout.fillWidth: true
                        height: 38
                        radius: 12
                        color: modelData.connected ? "#29FFFFFF" : (btMouse.containsMouse ? "#1CFFFFFF" : "#0FFFFFFF")
                        border.width: 1
                        border.color: modelData.connected ? "#E4E4E7" : "#1FFFFFFF"
                        scale: btMouse.pressed ? 0.98 : 1.0
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            Text {
                                text: "  " + modelData.name
                                color: "#F8FAFC"
                                font.family: "FontAwesome, Inter"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: modelData.connected ? "Conectado" : "Conectar"
                                color: modelData.connected ? "#D4D4D8" : "#A1A1AA"
                                font.family: "Inter"
                                font.pixelSize: 11
                            }
                        }
                        MouseArea {
                            id: btMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.toggleBtDevice(modelData.mac, modelData.connected)
                        }
                    }
                }
            }

            ActionPillBtn {
                Layout.fillWidth: true
                labelText: "  Buscar y vincular dispositivos"
                onClicked: backend.openBtManager()
            }
        }
    }

    // ==================== COMPONENTES REUTILIZABLES ====================
    component HeaderIconBtn: Rectangle {
        property string iconText: ""
        property color iconColor: "#F8FAFC"
        signal clicked()

        width: 30
        height: 28
        radius: 12
        color: mArea.containsMouse ? "#1CFFFFFF" : "#0FFFFFFF"
        border.width: 1
        border.color: "#1FFFFFFF"
        scale: mArea.pressed ? 0.97 : 1.0
        Behavior on color { ColorAnimation { duration: 180 } }
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

        Text {
            anchors.centerIn: parent
            text: iconText
            color: iconColor
            font.family: "FontAwesome"
            font.pixelSize: 12
        }
        MouseArea {
            id: mArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component QuickTile: Rectangle {
        property string iconText: ""
        property string titleText: ""
        property string subText: ""
        property bool active: false
        property bool hasArrow: false
        signal toggled()
        signal arrowClicked()

        height: 58
        radius: 14
        color: active ? "#E4E4E7" : (tileMouse.containsMouse ? "#26FFFFFF" : "#14FFFFFF")
        border.width: 1
        border.color: active ? "#FFFFFF" : "#1AFFFFFF"
        scale: tileMouse.pressed ? 0.97 : 1.0
        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.color { ColorAnimation { duration: 160 } }
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 10
            spacing: 10

            Rectangle {
                width: 32
                height: 32
                radius: 999
                color: active ? "#1C1C1E" : "#1AFFFFFF"
                Behavior on color { ColorAnimation { duration: 160 } }

                Text {
                    anchors.centerIn: parent
                    text: iconText
                    color: active ? "#F4F4F5" : "#F4F4F5"
                    font.family: "FontAwesome"
                    font.pixelSize: 13
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: titleText
                    color: active ? "#1C1C1E" : "#F4F4F5"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Text {
                    text: subText
                    color: active ? "#3F3F46" : "#A1A1AA"
                    font.family: "Inter"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Rectangle {
                visible: hasArrow
                width: 24
                height: 28
                radius: 8
                color: arrMouse.containsMouse ? (active ? "#18000000" : "#1CFFFFFF") : "transparent"
                z: 2
                Text {
                    anchors.centerIn: parent
                    text: ""
                    color: active ? "#1C1C1E" : "#A1A1AA"
                    font.family: "FontAwesome"
                    font.pixelSize: 11
                }
                MouseArea {
                    id: arrMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: arrowClicked()
                }
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            anchors.rightMargin: hasArrow ? 34 : 0
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: function(mouse) {
                if (mouse.button === Qt.RightButton && hasArrow) {
                    arrowClicked()
                } else {
                    toggled()
                }
            }
        }
    }

    component CapsuleSlider: RowLayout {
        property string iconText: ""
        property int value: 50
        property int minVal: 0
        property int maxVal: 100
        signal iconClicked()
        signal movedValue(int val)

        spacing: 10

        Text {
            text: iconText
            color: "#F8FAFC"
            font.family: "FontAwesome"
            font.pixelSize: 14
            Layout.preferredWidth: 20
            horizontalAlignment: Text.AlignHCenter
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: iconClicked()
            }
        }

        Rectangle {
            id: track
            Layout.fillWidth: true
            height: 24
            radius: 999
            color: "#CC09090B"
            border.width: 1
            border.color: "#1FFFFFFF"
            clip: true

            property real frac: Math.max(0, Math.min(1, (value - minVal) / (maxVal - minVal)))

            Rectangle {
                height: parent.height
                width: Math.max(24, parent.width * parent.frac)
                radius: 999
                color: "#FFFFFF"
                Behavior on width { NumberAnimation { duration: 70 } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                function updatePos(mx) {
                    var ratio = Math.max(0, Math.min(1, mx / width))
                    var nv = Math.round(minVal + ratio * (maxVal - minVal))
                    movedValue(nv)
                }
                onPressed: function(mouse) { updatePos(mouse.x) }
                onPositionChanged: function(mouse) { if (pressed) updatePos(mouse.x) }
                onWheel: function(wheel) {
                    var step = wheel.angleDelta.y > 0 ? 5 : -5
                    var nv = Math.max(minVal, Math.min(maxVal, value + step))
                    movedValue(nv)
                }
            }
        }

        Text {
            text: value + "%"
            color: "#A1A1AA"
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            Layout.preferredWidth: 34
            horizontalAlignment: Text.AlignRight
        }
    }

    component SwitchPill: Rectangle {
        property bool checked: false
        signal toggled()
        width: 42
        height: 24
        radius: 999
        color: checked ? "#E4E4E7" : "#27272A"
        Behavior on color { ColorAnimation { duration: 160 } }

        Rectangle {
            width: 18
            height: 18
            radius: 999
            y: 3
            x: parent.checked ? parent.width - 21 : 3
            color: parent.checked ? "#1C1C1E" : "#F4F4F5"
            Behavior on x { SpringAnimation { spring: 5; damping: 0.35 } }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component ActionPillBtn: Rectangle {
        property string labelText: ""
        property bool primary: false
        signal clicked()

        height: 36
        radius: 10
        color: primary ? "#E4E4E7" : (apMouse.containsMouse ? "#26FFFFFF" : "#14FFFFFF")
        border.width: 1
        border.color: primary ? "#FFFFFF" : "#1AFFFFFF"
        scale: apMouse.pressed ? 0.97 : 1.0
        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

        Text {
            anchors.centerIn: parent
            text: labelText
            color: primary ? "#1C1C1E" : "#F4F4F5"
            font.family: "FontAwesome, Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: apMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }
}
