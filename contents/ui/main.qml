/*
    SPDX-FileCopyrightText: 2026 Pager Widget Contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property int desktopCount: desktopInfo.desktopIds.length
    readonly property int layoutRows: Math.max(1, desktopInfo.desktopLayoutRows)
    readonly property int layoutColumns: Math.max(1, Math.ceil(desktopCount / layoutRows))
    readonly property int cornerRadius: Plasmoid.configuration.cornerRadius ?? 3
    readonly property int borderWidth: Plasmoid.configuration.borderWidth ?? 1
    readonly property string display: Plasmoid.configuration.display || "text"
    property int hoveredIndex: -1

    preferredRepresentation: compactRepresentation

    toolTipSubText: hoveredIndex >= 0 ? (desktopInfo.desktopNames[hoveredIndex] ?? "") : ""

    TaskManager.VirtualDesktopInfo {
        id: desktopInfo
    }

    // KWin only exposes switching virtual desktops through the read-write
    // "current" property, so it is set over D-Bus.
    DBus.Properties {
        id: kwinDesktops
        busType: DBus.BusType.Session
        service: "org.kde.KWin"
        path: "/VirtualDesktopManager"
        iface: "org.kde.KWin.VirtualDesktopManager"
    }

    function switchToDesktop(desktopId) {
        kwinDesktops.properties.current = desktopId;
    }

    compactRepresentation: Item {
        id: representation

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real aspectRatio: (root.layoutColumns / root.layoutRows) * (16 / 9)
        readonly property real spacing: Kirigami.Units.smallSpacing
        readonly property real cellWidth: Math.max(1, Math.floor((width - spacing * (root.layoutColumns - 1)) / root.layoutColumns))
        readonly property real cellHeight: Math.max(1, Math.floor((height - spacing * (root.layoutRows - 1)) / root.layoutRows))

        Layout.fillWidth: vertical
        Layout.fillHeight: !vertical
        Layout.minimumWidth: vertical ? 1 : Math.floor(height * aspectRatio)
        Layout.maximumWidth: vertical ? Infinity : Math.floor(height * aspectRatio)
        Layout.minimumHeight: vertical ? Math.floor(width / aspectRatio) : 1
        Layout.maximumHeight: vertical ? Math.floor(width / aspectRatio) : Infinity

        Grid {
            anchors.fill: parent
            rows: root.layoutRows
            columns: root.layoutColumns
            spacing: representation.spacing

            Repeater {
                model: root.desktopCount

                Rectangle {
                    id: cell

                    required property int index
                    readonly property string desktopId: desktopInfo.desktopIds[index]
                    readonly property bool isCurrent: desktopId === desktopInfo.currentDesktop
                    readonly property bool isHovered: root.hoveredIndex === index

                    width: representation.cellWidth
                    height: representation.cellHeight
                    radius: root.cornerRadius
                    color: isCurrent ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor
                    border.width: root.borderWidth
                    border.color: isHovered ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor

                    TaskManager.TasksModel {
                        id: minimizedTasks
                        virtualDesktop: cell.desktopId
                        filterByVirtualDesktop: true
                        filterNotMinimized: true
                        groupMode: TaskManager.TasksModel.GroupApplications
                        sortMode: TaskManager.TasksModel.SortLastActivated
                    }

                    Text {
                        anchors.fill: parent
                        anchors.margins: 2 + root.borderWidth
                        visible: root.display !== "icons"
                        text: root.display === "number"
                            ? String(cell.index + 1)
                            : (desktopInfo.desktopNames[cell.index] || String(cell.index + 1))
                        color: cell.isCurrent ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        font: Kirigami.Theme.smallFont
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Flow {
                        anchors.fill: parent
                        anchors.margins: 2 + root.borderWidth
                        spacing: 2
                        visible: root.display === "icons"

                        Repeater {
                            model: minimizedTasks

                            Kirigami.Icon {
                                readonly property int iconSize: Math.max(8, Math.min(Kirigami.Units.iconSizes.small, cell.height - 4 - 2 * root.borderWidth, cell.width - 4 - 2 * root.borderWidth))
                                width: iconSize
                                height: iconSize
                                source: model.decoration
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.switchToDesktop(cell.desktopId)
                        onEntered: root.hoveredIndex = cell.index
                        onExited: {
                            if (root.hoveredIndex === cell.index) {
                                root.hoveredIndex = -1;
                            }
                        }
                    }
                }
            }
        }
    }
}
