// Date and month calendar shown from the clock, today in red like macOS.
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: cal
    property date now: new Date()
    property int month: now.getMonth()
    property int year: now.getFullYear()
    readonly property var loc: Qt.locale("es_ES")
    spacing: 8

    function reset() { now = new Date(); month = now.getMonth(); year = now.getFullYear(); }
    function shift(d) { let m = month + d, y = year; if (m < 0) { m = 11; y--; } if (m > 11) { m = 0; y++; } month = m; year = y; }

    Item { implicitWidth: 272; implicitHeight: 0 }

    Text {
        Layout.leftMargin: 8; Layout.topMargin: 4
        text: { const s = cal.loc.toString(cal.now, "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1); }
        color: Theme.text; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: grid.implicitHeight + head.implicitHeight + 28
        radius: 16; color: Theme.tile; border.width: 1; border.color: Theme.tileRim

        RowLayout {
            id: head
            x: 12; y: 10; width: parent.width - 24
            Text {
                Layout.fillWidth: true
                text: cal.loc.standaloneMonthName(cal.month, Locale.LongFormat).toUpperCase() + (cal.year !== cal.now.getFullYear() ? " " + cal.year : "")
                color: Theme.red; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.4
                renderType: Text.NativeRendering
            }
            Repeater {
                model: ["", ""]
                Text {
                    required property int index
                    required property string modelData
                    text: modelData; color: Theme.textDim; font.family: Theme.iconFont; font.pixelSize: 10
                    MouseArea { anchors.fill: parent; anchors.margins: -7; onClicked: cal.shift(parent.index === 0 ? -1 : 1) }
                }
            }
        }

        GridLayout {
            id: grid
            x: 8; y: head.y + head.height + 8; width: parent.width - 16
            columns: 7; rowSpacing: 1; columnSpacing: 0
            Repeater {
                model: ["L", "M", "X", "J", "V", "S", "D"]
                Text {
                    required property string modelData
                    Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                    text: modelData; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }
            }
            Repeater {
                model: {
                    const first = new Date(cal.year, cal.month, 1);
                    const lead = (first.getDay() + 6) % 7;
                    const days = new Date(cal.year, cal.month + 1, 0).getDate();
                    const out = [];
                    for (let i = 0; i < lead; i++) out.push(0);
                    for (let d = 1; d <= days; d++) out.push(d);
                    return out;
                }
                Item {
                    required property int modelData
                    readonly property bool today: modelData === cal.now.getDate() && cal.month === cal.now.getMonth() && cal.year === cal.now.getFullYear()
                    Layout.fillWidth: true
                    implicitHeight: 30
                    Rectangle { anchors.centerIn: parent; width: 26; height: 26; radius: 13; color: Theme.red; visible: parent.today }
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData > 0 ? parent.modelData : ""
                        color: Theme.text; font.family: Theme.font; font.pixelSize: 13
                        font.weight: parent.today ? Font.Bold : Font.Normal
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
