import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1280
    height: 720
    color: "#0D0B14"

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorText: ""

    TextConstants { id: textConstants }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorText = "Contraseña incorrecta"
            passwordField.text = ""
            passwordField.focus = true
        }
        function onLoginSucceeded() {
            root.errorText = ""
        }
    }

    // Fondo de pantalla morado de LumaDE
    Image {
        id: bgImage
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Viñeta oscura sutil para legibilidad perfecta
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#440D0B14" }
            GradientStop { position: 0.5; color: "#220D0B14" }
            GradientStop { position: 1.0; color: "#770D0B14" }
        }
    }

    // Reloj y fecha justo arriba del bloque central
    Column {
        anchors.bottom: loginColumn.top
        anchors.bottomMargin: 28
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Text {
            id: dateLabel
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#D8CCF8"
            font.family: "Inter"
            font.pixelSize: 18
            font.weight: Font.Medium
            text: Qt.formatDate(new Date(), "dddd, d 'de' MMMM")
        }

        Text {
            id: clockLabel
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#F5F2FC"
            font.family: "Inter"
            font.pixelSize: 72
            font.weight: Font.Bold
            text: Qt.formatTime(new Date(), "HH:mm")
        }

        Timer {
            interval: 5000
            running: true
            repeat: true
            onTriggered: {
                clockLabel.text = Qt.formatTime(new Date(), "HH:mm")
                dateLabel.text = Qt.formatDate(new Date(), "dddd, d 'de' MMMM")
            }
        }
    }

    // Bloque central de usuario y contraseña en el medio de la pantalla
    Column {
        id: loginColumn
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 36
        spacing: 14

        // Avatar circular con aro violeta
        Rectangle {
            width: 84
            height: 84
            radius: 42
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#CC1B162B"
            border.color: "#9D6BFF"
            border.width: 2.5

            Text {
                anchors.centerIn: parent
                color: "#F3F0FA"
                font.family: "Inter"
                font.pixelSize: 32
                font.weight: Font.Bold
                text: {
                    var name = userCombo.currentText
                    return name && name.length > 0 ? name.charAt(0).toUpperCase() : "L"
                }
            }
        }

        // Selector de usuario
        QQC2.ComboBox {
            id: userCombo
            width: 230
            height: 32
            anchors.horizontalCenter: parent.horizontalCenter
            model: userModel
            textRole: "name"
            currentIndex: root.userIndex
            visible: userModel.count > 1

            background: Rectangle {
                color: "#AA1B162B"
                radius: 10
                border.color: "#463D66"
                border.width: 1
            }
            contentItem: Text {
                text: userCombo.displayText
                color: "#F3F0FA"
                font.family: "Inter"
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Nombre del usuario cuando hay uno solo
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: userModel.count <= 1
            text: userCombo.currentText
            color: "#F3F0FA"
            font.family: "Inter"
            font.pixelSize: 18
            font.weight: Font.DemiBold
        }

        // Campo de contraseña tipo píldora estilo macOS
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            Rectangle {
                width: 246
                height: 40
                radius: 20
                color: "#CC181426"
                border.color: passwordField.activeFocus ? "#9D6BFF" : "#463D66"
                border.width: passwordField.activeFocus ? 1.8 : 1

                TextInput {
                    id: passwordField
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: "#F5F2FC"
                    selectionColor: "#9D6BFF"
                    font.family: "Inter"
                    font.pixelSize: 14
                    focus: true

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Contraseña..."
                        color: "#8E85AD"
                        font.family: "Inter"
                        font.pixelSize: 13
                        visible: passwordField.text.length === 0
                    }

                    Keys.onReturnPressed: sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
                    Keys.onEnterPressed: sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
                }
            }

            // Botón circular de entrar
            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: loginMouse.containsMouse ? "#B084FF" : "#9D6BFF"

                Text {
                    anchors.centerIn: parent
                    text: "➔"
                    color: "#FFFFFF"
                    font.pixelSize: 16
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
                }
            }
        }

        // Mensaje de error
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.errorText
            color: "#FB7185"
            font.family: "Inter"
            font.pixelSize: 13
            visible: root.errorText.length > 0
        }
    }

    // Barra inferior discreta: selector de sesión a la izquierda, energía a la derecha
    RowLayout {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20

        QQC2.ComboBox {
            id: sessionCombo
            Layout.preferredWidth: 160
            Layout.preferredHeight: 32
            model: sessionModel
            textRole: "name"
            currentIndex: root.sessionIndex

            background: Rectangle {
                color: "#99181426"
                radius: 10
                border.color: "#3A3159"
                border.width: 1
            }
            contentItem: Text {
                text: sessionCombo.displayText
                color: "#D8CCF8"
                font.family: "Inter"
                font.pixelSize: 12
                leftPadding: 10
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }

        Item { Layout.fillWidth: true }

        Row {
            spacing: 10

            Rectangle {
                width: 96
                height: 32
                radius: 10
                color: rebootMouse.containsMouse ? "#CC2A2342" : "#99181426"
                border.color: "#3A3159"
                border.width: 1
                visible: sddm.canReboot

                Text {
                    anchors.centerIn: parent
                    text: "Reiniciar"
                    color: "#E8E2F7"
                    font.family: "Inter"
                    font.pixelSize: 12
                }
                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            Rectangle {
                width: 90
                height: 32
                radius: 10
                color: powerMouse.containsMouse ? "#CCFB7185" : "#99181426"
                border.color: "#3A3159"
                border.width: 1
                visible: sddm.canPowerOff

                Text {
                    anchors.centerIn: parent
                    text: "Apagar"
                    color: "#F3F0FA"
                    font.family: "Inter"
                    font.pixelSize: 12
                }
                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }
}
