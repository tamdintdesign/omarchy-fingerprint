import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
    id: root
    moduleName: "mus.fingerprint"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    property bool popupOpen: false
    property string sensor: "unknown"
    property int enrolled: 0
    property bool synapticsUsb: false
    property bool lockConfigured: false

    function close() { popupOpen = false }
    function refresh() { if (!probe.running) probe.running = true }

    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

    Process {
        id: probe
        command: ["/usr/bin/bash", decodeURIComponent(Qt.resolvedUrl("status.sh").toString()).replace(/^file:\/\//, "")]
        stdout: StdioCollector {
            id: output
            waitForEnd: true
        }
        onExited: function(exitCode) {
            const match = output.text.trim().match(/^(ready|missing|error) (\d{1,2}) ([01]) ([01])$/)
            root.sensor = exitCode === 0 && match ? match[1] : "error"
            root.enrolled = match ? Number(match[2]) : 0
            root.synapticsUsb = !!match && match[3] === "1"
            root.lockConfigured = !!match && match[4] === "1"
        }
    }

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰈷"
        tooltipText: strings.t("title")
        onPressed: function(mouseButton) {
            if (mouseButton !== Qt.LeftButton) return
            root.popupOpen = !root.popupOpen
            if (root.popupOpen) root.refresh()
        }
    }

    PopupCard {
        id: popup
        anchorItem: root
        bar: root.bar
        owner: root
        open: root.popupOpen
        contentWidth: popup.fittedContentWidth(Style.space(340))
        contentHeight: popup.fittedContentHeight(column.implicitHeight)

        component PanelText: Text {
            width: parent.width
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
        }

        Column {
            id: column
            width: parent.width
            spacing: Style.space(7)

            PanelText {
                text: strings.t("title")
                font.pixelSize: Style.font.subtitle
                font.bold: true
            }
            PanelText {
                text: probe.running ? strings.t("checking")
                    : strings.t(root.sensor === "ready" ? "ready"
                      : root.sensor === "missing" && root.synapticsUsb ? "usbOnly"
                      : root.sensor === "missing" ? "missing" : "error")
            }
            PanelText {
                visible: root.synapticsUsb
                text: "Synaptics · 06cb:00b7"
            }
            PanelText {
                visible: root.sensor === "ready"
                text: strings.tn("enrolled", root.enrolled).arg(Commons.I18n.formatNumber(root.enrolled))
            }
            PanelText {
                visible: root.sensor === "ready"
                text: strings.t(root.lockConfigured ? "lockConfigured" : "lockNotConfigured")
            }
            Button {
                text: strings.t("enroll")
                width: parent.width
                bordered: true
                focusable: true
                enabled: !probe.running
                onClicked: {
                    root.close()
                    Quickshell.execDetached(["omarchy", "setup", "security", "fingerprint"])
                }
            }
            Button {
                text: strings.t("verify")
                width: parent.width
                bordered: true
                focusable: true
                enabled: !probe.running && root.sensor === "ready" && root.enrolled > 0
                onClicked: {
                    root.close()
                    Quickshell.execDetached(["xdg-terminal-exec", "/usr/bin/bash", "-c",
                        "fprintd-verify; printf '\\n'; read -r"])
                }
            }
            Button {
                text: strings.t("refresh")
                width: parent.width
                focusable: true
                enabled: !probe.running
                onClicked: root.refresh()
            }
        }
    }
}
