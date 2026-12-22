import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    required property var tasks
    required property int iconSize
    readonly property real maxSize: Math.min(height, iconSize > 0 ? iconSize : Kirigami.Units.iconSizes.small)
    readonly property real slotWidth: maxSize + 2
    implicitWidth: layout.implicitWidth

    RowLayout {
        id: layout
        anchors.centerIn: parent
        width: Math.min(parent.width, implicitWidth)
        height: parent.height
        spacing: 0

        Repeater {
            model: root.tasks

            Item {
                required property var model
                required property var decoration

                visible: model.IsWindow
                Layout.minimumWidth: 0
                Layout.preferredWidth: root.slotWidth
                Layout.fillWidth: true
                Layout.fillHeight: true

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Math.min(root.maxSize, parent.width)
                    height: width
                    source: parent.decoration
                    roundToIconSize: false
                }
            }
        }
    }
}
