import QtQuick
import QtQuick.Layouts
import "js/State.js" as State
import "js/Theme.js" as Theme

// Pestaña «Historial» de la ventana Ctrl+P: los últimos objetos que se
// han mirado con Ctrl+D (lo guarda PriceChecker en .price-history.json).
Item {
    id: root

    property bool isOpen: false
    property var  history: State.getHistory()
    property int  nowTick: 0          // fuerza a recalcular «hace X min»

    Component.onCompleted: State.addHistoryListener(function(arr) { root.history = arr })

    Timer {
        interval: 30000; repeat: true; running: root.isOpen
        onTriggered: root.nowTick++
    }
    onIsOpenChanged: if (isOpen) nowTick++

    function ago(ts) {
        var _ = root.nowTick
        var s = Math.max(0, Math.floor((Date.now() - ts) / 1000))
        if (s < 60)    return "ahora"
        if (s < 3600)  return "hace " + Math.floor(s / 60) + " min"
        if (s < 86400) return "hace " + Math.floor(s / 3600) + " h"
        return "hace " + Math.floor(s / 86400) + " d"
    }

    function rarityColor(r) {
        switch (r) {
            case "Rare":     return "#ffff77"
            case "Unique":   return "#af6025"
            case "Magic":    return "#8888ff"
            case "Currency": return Theme.text2
            default:         return Theme.text
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                font.family: Theme.sans
                text: root.history.length === 0
                      ? "Aún no has mirado ningún precio. Pulsa Ctrl+D sobre un objeto en el juego."
                      : root.history.length + " últimos precios (Ctrl+D) · clic para abrir en trade"
                color: Theme.text3
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
            Rectangle {
                visible: root.history.length > 0
                implicitWidth: clearLbl.implicitWidth + 16; implicitHeight: 22; radius: 6
                color: clearMa.containsMouse ? Theme.negBg : "transparent"
                border.color: Theme.line2; border.width: 1
                Text {
                    id: clearLbl
                    anchors.centerIn: parent
                    text: "Borrar historial"
                    font.family: Theme.sans; font.pixelSize: 10
                    color: clearMa.containsMouse ? Theme.neg : Theme.text3
                }
                MouseArea {
                    id: clearMa
                    anchors.fill: parent; hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: State.clearHistory()
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: root.history
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                width: ListView.view.width
                height: 44
                radius: 6
                color: rowMa.containsMouse && modelData.tradeUrl ? Theme.bg3 : Theme.bg2
                border.color: Theme.line; border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10; anchors.rightMargin: 10
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: root.rarityColor(modelData.rarity)
                            font.family: Theme.sans; font.pixelSize: 12; font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.ago(modelData.ts) + (modelData.detail ? "  ·  " + modelData.detail : "")
                                  + (modelData.league && modelData.league !== State.getLeague()
                                     ? "  ·  " + modelData.league : "")
                            color: Theme.text4
                            font.family: Theme.sans; font.pixelSize: 9
                            elide: Text.ElideRight
                        }
                    }
                    Text {
                        text: modelData.value !== null && modelData.value !== undefined
                              ? "≈ " + State.formatEx(modelData.value) : "—"
                        color: Theme.accent
                        font.family: Theme.serif; font.pixelSize: 15; font.bold: true
                    }
                    Text {
                        visible: !!modelData.tradeUrl
                        text: "→"
                        color: Theme.info
                        font.pixelSize: 13
                    }
                }

                MouseArea {
                    id: rowMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: modelData.tradeUrl ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: if (modelData.tradeUrl) Qt.openUrlExternally(modelData.tradeUrl)
                }
            }
        }
    }
}
