import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// PRESIONLAB Minimal: reloj grande, usuario, campo de contraseña con línea
// de acento abajo y una franja inferior con host y marca. Sin wallpaper.
Item {
  id: root

  property string backgroundPath: ""
  property int backgroundVersion: 0
  property bool fingerprintConfigured: false
  property bool authenticatingPassword: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: true
  property bool loadBackground: true
  property string passwordText: ""
  property bool syncingPasswordText: false

  readonly property string placeholderText: "contraseña"
  readonly property int fieldWidth: 360
  readonly property int fieldHeight: 48
  readonly property string displayFont: "Red Hat Display"
  readonly property string monoFont: "Red Hat Mono"
  readonly property color ground: "#111111"
  readonly property color surface: "#151515"
  readonly property color line: "#292929"
  readonly property color textBright: "#e0e0e0"
  readonly property color textBody: "#c7c7c7"
  readonly property color textMuted: "#a3a3a3"
  readonly property color textDim: "#707070"
  readonly property bool showPasswordCursor: inputEnabled && !authenticatingPassword && failureMessage.length === 0
  readonly property bool errorState: failureMessage.length > 0
  property date now: new Date()

  signal submitPassword(string password)
  signal passwordTextEdited(string password)
  signal clearFailureRequested()
  signal wakeRequested()

  function forcePasswordFocus() {
    passwordInput.forceActiveFocus()
  }

  function clearPassword() {
    passwordTextEdited("")
  }

  function syncPasswordText() {
    if (passwordInput.text === passwordText) return
    syncingPasswordText = true
    passwordInput.text = passwordText
    syncingPasswordText = false
  }

  onPasswordTextChanged: syncPasswordText()
  onInputEnabledChanged: {
    if (inputEnabled) Qt.callLater(forcePasswordFocus)
  }
  Component.onCompleted: {
    syncPasswordText()
    if (inputEnabled) Qt.callLater(forcePasswordFocus)
  }

  Timer {
    interval: 1000
    running: root.visible
    repeat: true
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }

  FileView {
    id: hostnameFile
    path: "/etc/hostname"
  }

  Rectangle {
    anchors.fill: parent
    color: root.ground

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      onClicked: { root.wakeRequested(); root.forcePasswordFocus() }
      onPositionChanged: root.wakeRequested()
    }

    Column {
      id: clockBlock
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: form.top
      anchors.bottomMargin: Math.round(parent.height * 0.1)
      spacing: 18

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(root.now, "HH:mm")
        color: root.textBright
        font.family: root.displayFont
        font.weight: Font.ExtraLight
        font.pixelSize: 136
        font.letterSpacing: -2
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.now.toLocaleDateString(Qt.locale("es_ES"), "dddd d 'de' MMMM").toUpperCase()
        color: root.textMuted
        font.family: root.displayFont
        font.pixelSize: 16
        font.letterSpacing: 3.2
      }
    }

    Column {
      id: form
      width: root.fieldWidth
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: parent.verticalCenter
      anchors.topMargin: Math.round(parent.height * 0.06)
      spacing: 18

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Quickshell.env("USER") || ""
        color: root.textBody
        font.family: root.monoFont
        font.pixelSize: 15
      }

      Rectangle {
        id: inputField
        width: root.fieldWidth
        height: root.fieldHeight
        color: root.surface
        border.width: 1
        border.color: root.errorState ? Commons.Color.lock.textError : root.line
        clip: true

        Rectangle {
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          height: 1
          color: root.errorState ? Commons.Color.lock.textError : Commons.Color.accent
        }

        TextInput {
          id: passwordInput
          anchors.fill: parent
          anchors.leftMargin: 16
          anchors.rightMargin: 16
          verticalAlignment: TextInput.AlignVCenter
          horizontalAlignment: TextInput.AlignHCenter
          activeFocusOnPress: true
          clip: true
          enabled: root.inputEnabled && !root.authenticatingPassword
          readOnly: root.authenticatingPassword
          echoMode: TextInput.Password
          passwordCharacter: "•"
          passwordMaskDelay: 0
          color: root.textBright
          selectionColor: Commons.Color.lock.selection
          selectedTextColor: root.textBright
          font.family: root.monoFont
          font.pixelSize: text.length > 0 ? 20 : 15
          font.letterSpacing: text.length > 0 ? 4 : 0
          cursorVisible: activeFocus && root.showPasswordCursor && text.length > 0
          cursorDelegate: Rectangle {
            width: 2
            color: Commons.Color.accent
            visible: passwordInput.cursorVisible
          }

          onTextChanged: {
            if (!root.syncingPasswordText) root.passwordTextEdited(text)
            if (text.length > 0) {
              root.wakeRequested()
            }
            if (text.length > 0 && root.failureMessage.length > 0) root.clearFailureRequested()
          }

          onAccepted: {
            var submitted = root.passwordText
            root.passwordTextEdited("")
            if (submitted.length > 0) root.submitPassword(submitted)
          }

          Keys.onPressed: function(event) {
            root.wakeRequested()
            if (event.key === Qt.Key_Escape || (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_U)) {
              root.passwordTextEdited("")
              event.accepted = true
            }
          }
        }

        Text {
          textFormat: Text.PlainText
          anchors.fill: passwordInput
          text: root.authenticatingPassword ? "verificando…" : (root.errorState ? root.failureMessage : root.placeholderText)
          visible: passwordInput.text.length === 0
          color: root.authenticatingPassword ? root.textBody : (root.errorState ? Commons.Color.lock.textError : root.textDim)
          font.family: root.monoFont
          font.pixelSize: 15
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          elide: Text.ElideRight
        }
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.fingerprintConfigured ? "Enter o huella para desbloquear" : "Enter para desbloquear"
        color: root.textDim
        font.family: root.monoFont
        font.pixelSize: 12
      }
    }

    Item {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      anchors.margins: 28
      height: 20

      Row {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: 18
          height: 3
          color: Commons.Color.accent
        }

        Row {
          readonly property string host: hostnameFile.text().trim()
          readonly property bool branded: /LAB$/i.test(host)
          anchors.verticalCenter: parent.verticalCenter

          Text {
            text: parent.branded ? parent.host.slice(0, -3) : parent.host
            color: root.textMuted
            font.family: root.displayFont
            font.pixelSize: 13
          }

          Text {
            visible: parent.branded
            text: parent.host.slice(-3)
            color: Commons.Color.accent
            font.family: root.displayFont
            font.pixelSize: 13
          }
        }
      }

      // Logo: "PRESION" en gris y "LAB" en el color de acento
      Row {
        anchors.centerIn: parent

        Text {
          text: "PRESION"
          color: root.textDim
          font.family: root.displayFont
          font.weight: Font.Light
          font.pixelSize: 13
          font.letterSpacing: 5.2
        }

        Text {
          text: "LAB"
          color: Commons.Color.accent
          font.family: root.displayFont
          font.weight: Font.Light
          font.pixelSize: 13
          font.letterSpacing: 5.2
        }
      }
    }
  }
}
