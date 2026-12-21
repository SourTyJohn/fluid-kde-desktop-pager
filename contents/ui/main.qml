/*
    SPDX-FileCopyrightText: 2026 Pager Widget Contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property int desktopCount: desktopInfo.desktopIds.length
    readonly property int layoutRows: Math.max(1, desktopInfo.desktopLayoutRows)
    readonly property int layoutColumns: Math.max(1, Math.ceil(desktopCount / layoutRows))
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

        readonly property real spacing: Kirigami.Units.smallSpacing
        readonly property real cellWidth: Math.max(1, Math.floor((width - spacing * (root.layoutColumns - 1)) / root.layoutColumns))
        readonly property real cellHeight: Math.max(1, Math.floor((height - spacing * (root.layoutRows - 1)) / root.layoutRows))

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
                    readonly property bool isCurrent: desktopInfo.desktopIds[index] === desktopInfo.currentDesktop
                    readonly property bool isHovered: root.hoveredIndex === index

                    width: representation.cellWidth
                    height: representation.cellHeight
                    radius: 3
                    color: isCurrent ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor
                    border.width: 1
                    border.color: isHovered ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor

                    Text {
                        anchors.fill: parent
                        anchors.margins: 2
                        text: desktopInfo.desktopNames[cell.index] || String(cell.index + 1)
                        color: cell.isCurrent ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        font: Kirigami.Theme.smallFont
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.switchToDesktop(desktopInfo.desktopIds[cell.index])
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
