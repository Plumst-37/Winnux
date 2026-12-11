import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    width: Math.min(392, availableWidth)
    height: Math.min(availableHeight, mainLayout.implicitHeight + 32)
    property int availableWidth: 392
    property int availableHeight: 720
    radius: 20
    antialiasing: true
    color: lightTheme ? "#F5F7FD" : "#171B26"
    border.width: 1
    border.color: lightTheme ? "#CDD7EB" : "#343D52"

    property bool lightTheme: false
    readonly property color textColor: lightTheme ? "#1C2741" : "#F3F5FA"
    readonly property color mutedText: lightTheme ? "#52617C" : "#AEB9CE"
    readonly property color secondaryText: lightTheme ? "#3D4D6B" : "#D4DCEC"
    readonly property color inputColor: lightTheme ? "#E2E9F9" : "#121622"
    readonly property color surfaceColor: lightTheme ? "#E7EDFA" : "#232A39"
    readonly property color accentText: lightTheme ? "#334D9C" : "#AFC4FF"
    readonly property color dangerColor: lightTheme ? "#B12545" : "#FF9CA9"

    function tint(alpha) {
        return lightTheme ? Qt.rgba(0.10, 0.18, 0.34, alpha) : Qt.rgba(1, 1, 1, alpha)
    }

    property string currentPage: "main"
    property string pendingSsid: ""
    property bool showPassword: false

    Connections {
        target: backend
        function onPanelOpened() {
            root.currentPage = "main"
            root.pendingSsid = ""
            root.showPassword = false
            panelScroll.contentY = 0
            root.forceActiveFocus()
        }
        function onWifiPasswordRequired(ssid) {
            if (root.currentPage === "wifi") {
                root.pendingSsid = ssid
                passField.text = ""
                passField.forceActiveFocus()
            }
        }
    }

    onCurrentPageChanged: panelScroll.contentY = 0

    Keys.onEscapePressed: {
        if (root.currentPage !== "main") {
            root.currentPage = "main"
        } else {
            backend.closeWindow()
        }
    }

    Flickable {
        id: panelScroll
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainLayout.implicitHeight + 32
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
    }

    Item {
        id: mainLayout
        parent: panelScroll.contentItem
        x: 16
        y: 16
        width: Math.max(0, panelScroll.width - 32)
        implicitHeight: currentPage === "main" ? mainCol.implicitHeight : (currentPage === "wifi" ? wifiCol.implicitHeight : btCol.implicitHeight)

        // ==================== PÁGINA PRINCIPAL ====================
        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 12
            visible: root.currentPage === "main"

            // 1. Cabecera minimalista
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Centro de Acción"
                    elide: Text.ElideRight
                    color: root.textColor
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }

                Rectangle {
                    visible: backend.batteryText !== ""
                    radius: 999
                    color: root.tint(0.06)
                    border.width: 1
                    border.color: root.tint(0.12)
                    implicitHeight: 28
                    implicitWidth: batLbl.implicitWidth + 16

                    Text {
                        id: batLbl
                        anchors.centerIn: parent
                        text: backend.batteryText
                        color: root.textColor
                        font.family: "FontAwesome, Inter"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                HeaderIconBtn {
                    iconText: ""
                    accessibleLabel: "Pantallas"
                    onClicked: backend.openDisplays()
                }

                HeaderIconBtn {
                    iconText: ""
                    accessibleLabel: "Configuración"
                    onClicked: backend.openSettings()
                }

                HeaderIconBtn {
                    iconText: ""
                    accessibleLabel: "Energía"
                    iconColor: root.dangerColor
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
                color: root.tint(0.06)
                border.width: 1
                border.color: root.tint(0.12)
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
                color: root.tint(0.06)
                border.width: 1
                border.color: root.tint(0.12)

                property var keys: ["power-saver", "balanced", "performance"]
                property var labels: ["Ahorro", "Equilibrado", "Rendimiento"]
                property int activeIdx: Math.max(0, keys.indexOf(backend.powerProfile))

                Rectangle {
                    y: 3
                    height: parent.height - 6
                    width: (parent.width - 6) / 3
                    x: 3 + parent.activeIdx * width
                    radius: 999
                    color: "#AFC4FF"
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
                                color: parent.parent.parent.activeIdx === index ? "#1C1C1E" : root.mutedText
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
                        color: root.mutedText
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                    }
                    Text {
                        text: "Limpiar"
                        color: root.accentText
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
                        color: root.tint(0.06)
                        border.width: 1
                        border.color: root.tint(0.12)
                        implicitHeight: nCol.implicitHeight + 14

                        Rectangle {
                            width: 3
                            height: parent.height - 12
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            radius: 2
                            color: "#AFC4FF"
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
                                color: root.textColor
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: modelData.body !== ""
                                text: modelData.body
                                color: root.mutedText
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
            visible: root.currentPage === "wifi"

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
                    color: root.textColor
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
                        color: root.mutedText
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
                                color: modelData.inUse ? root.tint(0.16) : (netMouse.containsMouse ? root.tint(0.11) : root.tint(0.06))
                                border.width: 1
                                border.color: modelData.inUse ? "#AFC4FF" : root.tint(0.12)
                                scale: netMouse.pressed ? 0.98 : 1.0
                                Behavior on color { ColorAnimation { duration: 150 } }
                                Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    Text {
                                        text: (modelData.inUse ? "✔  " : "  ") + modelData.ssid
                                        color: root.textColor
                                        font.family: "FontAwesome, Inter"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: (modelData.inUse ? "Conectado" : (modelData.saved ? "Guardada" : modelData.signal + "%")) + (modelData.locked ? " " : "")
                                        color: modelData.inUse ? root.secondaryText : root.mutedText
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
                                iconColor: root.dangerColor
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
                color: root.tint(0.06)
                border.width: 1
                border.color: "#AFC4FF"
                implicitHeight: authCol.implicitHeight + 20

                ColumnLayout {
                    id: authCol
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Text {
                        text: "Contraseña para «" + root.pendingSsid + "»"
                        color: root.textColor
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
                            color: root.inputColor
                            border.width: 1
                            border.color: passField.activeFocus ? "#AFC4FF" : root.tint(0.12)

                            TextInput {
                                id: passField
                                anchors.fill: parent
                                anchors.margins: 8
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                                color: root.textColor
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
                color: root.secondaryText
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
            visible: root.currentPage === "bt"

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                HeaderIconBtn {
                    iconText: ""
                    onClicked: root.currentPage = "main"
                }
                Text {
                    text: "Bluetooth"
                    color: root.textColor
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
                    color: root.mutedText
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                Text {
                    visible: backend.btOn && backend.btList.length === 0
                    text: "Sin dispositivos vinculados"
                    color: root.mutedText
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                Repeater {
                    model: backend.btOn ? backend.btList : []
                    Rectangle {
                        Layout.fillWidth: true
                        height: 38
                        radius: 12
                        color: modelData.connected ? root.tint(0.16) : (btMouse.containsMouse ? root.tint(0.11) : root.tint(0.06))
                        border.width: 1
                        border.color: modelData.connected ? "#AFC4FF" : root.tint(0.12)
                        scale: btMouse.pressed ? 0.98 : 1.0
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            Text {
                                text: "  " + modelData.name
                                color: root.textColor
                                font.family: "FontAwesome, Inter"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: modelData.connected ? "Conectado" : "Conectar"
                                color: modelData.connected ? root.secondaryText : root.mutedText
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
        property string accessibleLabel: ""
        property color iconColor: root.textColor
        signal clicked()

        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: accessibleLabel
        Accessible.onPressAction: clicked()
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()

        width: 30
        height: 28
        radius: 12
        color: mArea.containsMouse ? root.tint(0.11) : root.tint(0.06)
        border.width: 1
        border.color: activeFocus ? root.accentText : root.tint(0.12)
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

        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: titleText
        Accessible.description: subText
        Accessible.onPressAction: toggled()
        Keys.onSpacePressed: toggled()
        Keys.onReturnPressed: hasArrow ? arrowClicked() : toggled()

        height: 58
        radius: 14
        color: active ? "#AFC4FF" : (tileMouse.containsMouse ? root.tint(0.15) : root.tint(0.08))
        border.width: 1
        border.color: activeFocus ? root.accentText : (active ? "#FFFFFF" : root.tint(0.10))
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
                color: active ? "#1C1C1E" : root.tint(0.10)
                Behavior on color { ColorAnimation { duration: 160 } }

                Text {
                    anchors.centerIn: parent
                    text: iconText
                    color: active ? "#F3F5FA" : root.textColor
                    font.family: "FontAwesome"
                    font.pixelSize: 13
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: titleText
                    color: active ? "#1C1C1E" : root.textColor
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Text {
                    text: subText
                    color: active ? "#3F3F46" : root.mutedText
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
                color: arrMouse.containsMouse ? (active ? "#18000000" : root.tint(0.11)) : "transparent"
                z: 2
                Text {
                    anchors.centerIn: parent
                    text: ""
                    color: active ? "#1C1C1E" : root.mutedText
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
            color: root.textColor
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
            color: root.inputColor
            border.width: 1
            border.color: root.tint(0.12)
            clip: true

            property real frac: Math.max(0, Math.min(1, (value - minVal) / (maxVal - minVal)))

            Rectangle {
                height: parent.height
                width: parent.width * parent.frac
                radius: 999
                color: root.accentText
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
            color: root.mutedText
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
        color: checked ? "#AFC4FF" : root.surfaceColor
        Behavior on color { ColorAnimation { duration: 160 } }

        Rectangle {
            width: 18
            height: 18
            radius: 999
            y: 3
            x: parent.checked ? parent.width - 21 : 3
            color: parent.checked ? "#1C1C1E" : root.textColor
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

        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: labelText
        Accessible.onPressAction: clicked()
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()

        height: 36
        radius: 10
        color: primary ? "#AFC4FF" : (apMouse.containsMouse ? root.tint(0.15) : root.tint(0.08))
        border.width: 1
        border.color: activeFocus ? root.accentText : (primary ? "#FFFFFF" : root.tint(0.10))
        scale: apMouse.pressed ? 0.97 : 1.0
        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.32 } }

        Text {
            anchors.centerIn: parent
            text: labelText
            color: primary ? "#1C1C1E" : root.textColor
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
