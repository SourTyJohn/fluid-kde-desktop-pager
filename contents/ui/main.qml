/*
    SPDX-FileCopyrightText: 2026 Pager Widget Contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.config as KConfig
import org.kde.kcmutils as KCM
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property int desktopCount: desktopInfo.desktopIds.length
    readonly property int layoutColumns: Math.max(1, Math.ceil(desktopCount / Math.max(1, desktopInfo.desktopLayoutRows)))
    readonly property int layoutRows: Math.max(1, Math.ceil(desktopCount / layoutColumns))
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    readonly property rect screenGeometry: {
        const geometry = Plasmoid.containment ? Plasmoid.containment.screenGeometry : Qt.rect(0, 0, 0, 0);
        if (geometry.width > 0 && geometry.height > 0) {
            return geometry;
        }
        return Qt.rect(0, 0, Math.max(1, Screen.width), Math.max(1, Screen.height));
    }
    readonly property rect virtualGeometry: {
        const screens = Qt.application.screens;
        let minX = 0;
        let minY = 0;
        let maxX = 0;
        let maxY = 0;
        let first = true;

        for (let i = 0; i < screens.length; ++i) {
            const screen = screens[i];
            const x = screen.virtualX;
            const y = screen.virtualY;
            const right = x + screen.width;
            const bottom = y + screen.height;
            if (first) {
                minX = x;
                minY = y;
                maxX = right;
                maxY = bottom;
                first = false;
            } else {
                minX = Math.min(minX, x);
                minY = Math.min(minY, y);
                maxX = Math.max(maxX, right);
                maxY = Math.max(maxY, bottom);
            }
        }

        if (!first && maxX > minX && maxY > minY) {
            return Qt.rect(minX, minY, maxX - minX, maxY - minY);
        }
        return screenGeometry;
    }
    readonly property rect sourceGeometry: showOnlyCurrentScreen ? screenGeometry : virtualGeometry
    readonly property real sourceWidth: Math.max(1, sourceGeometry.width)
    readonly property real sourceHeight: Math.max(1, sourceGeometry.height)
    readonly property real screenAspect: sourceWidth / sourceHeight
    readonly property real aspectRatio: (layoutColumns / layoutRows) * screenAspect

    readonly property int cornerRadius: Plasmoid.configuration.cornerRadius ?? 3
    readonly property int windowRadius: Plasmoid.configuration.windowRadius ?? 0
    readonly property int desktopOpacity: Plasmoid.configuration.desktopOpacity ?? 100
    readonly property int currentDesktopOpacity: Plasmoid.configuration.currentDesktopOpacity ?? 100
    readonly property int borderWidth: Plasmoid.configuration.borderWidth ?? 1
    readonly property int spacing: Plasmoid.configuration.spacing ?? 2
    readonly property string display: Plasmoid.configuration.display || "text"
    readonly property bool showWindowOutlines: Plasmoid.configuration.showWindowOutlines ?? true
    readonly property bool showWindowIcons: Plasmoid.configuration.showWindowIcons ?? false
    readonly property bool iconsInWindows: showWindowIcons || (display === "icons" && showWindowOutlines)
    readonly property int fontSize: Plasmoid.configuration.fontSize ?? 0
    readonly property int iconSize: Plasmoid.configuration.iconSize ?? 0
    readonly property int windowBorderWidth: Plasmoid.configuration.windowBorderWidth ?? 1
    readonly property int windowOpacity: Plasmoid.configuration.windowOpacity ?? 25
    readonly property int activeWindowOpacity: Plasmoid.configuration.activeWindowOpacity ?? 55
    readonly property bool useThemeColors: Plasmoid.configuration.useThemeColors ?? true

    readonly property color backgroundColor: useThemeColors ? Kirigami.Theme.backgroundColor : (Plasmoid.configuration.backgroundColor ?? "#1b1e20")
    readonly property color currentColor: useThemeColors ? Kirigami.Theme.highlightColor : (Plasmoid.configuration.currentColor ?? "#3daee9")
    readonly property color textColor: useThemeColors ? Kirigami.Theme.textColor : (Plasmoid.configuration.textColor ?? "#eff0f1")
    readonly property color currentTextColor: useThemeColors ? Kirigami.Theme.highlightedTextColor : (Plasmoid.configuration.currentTextColor ?? "#1b1e20")
    readonly property color borderColor: useThemeColors ? Kirigami.Theme.disabledTextColor : (Plasmoid.configuration.borderColor ?? "#7f8c8d")
    readonly property color hoverBorderColor: useThemeColors ? Kirigami.Theme.highlightColor : (Plasmoid.configuration.hoverBorderColor ?? "#3daee9")
    readonly property color windowColor: useThemeColors ? Kirigami.Theme.textColor : (Plasmoid.configuration.windowColor ?? "#eff0f1")
    readonly property color activeWindowColor: useThemeColors ? Kirigami.Theme.textColor : (Plasmoid.configuration.activeWindowColor ?? "#ffffff")
    readonly property color windowBorderColor: useThemeColors ? Kirigami.Theme.textColor : (Plasmoid.configuration.windowBorderColor ?? "#eff0f1")

    readonly property bool wheelNavigation: Plasmoid.configuration.wheelNavigation ?? true
    readonly property bool wrapPage: Plasmoid.configuration.wrapPage ?? false
    readonly property bool showOnlyCurrentScreen: Plasmoid.configuration.showOnlyCurrentScreen ?? false
    readonly property bool showToolTips: Plasmoid.configuration.showToolTips ?? true
    readonly property string currentDesktopSelected: Plasmoid.configuration.currentDesktopSelected || "doNothing"

    readonly property var currentDesktopId: showOnlyCurrentScreen
        ? (desktopInfo.currentDesktopByScreenName(root.Screen.name) ?? desktopInfo.currentDesktop)
        : desktopInfo.currentDesktop
    readonly property int currentIndex: Math.max(0, desktopInfo.desktopIds.indexOf(currentDesktopId))

    Layout.fillWidth: vertical
    Layout.fillHeight: !vertical
    Layout.minimumWidth: vertical ? 1 : Math.floor(height * aspectRatio)
    Layout.maximumWidth: vertical ? Infinity : Math.floor(height * aspectRatio)
    Layout.minimumHeight: vertical ? Math.floor(width / aspectRatio) : 1
    Layout.maximumHeight: vertical ? Math.floor(width / aspectRatio) : Infinity

    Plasmoid.status: desktopCount > 1 ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus

    readonly property bool canManageDesktops: KConfig.KAuthorized.authorize("kcm_kwin_virtualdesktops")
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Add Virtual Desktop")
            icon.name: "list-add"
            visible: root.canManageDesktops
            onTriggered: root.desktopCall("createDesktop", "(us)", [root.desktopCount, ""])
        },
        PlasmaCore.Action {
            text: i18n("Remove Virtual Desktop")
            icon.name: "list-remove"
            visible: root.canManageDesktops
            enabled: root.desktopCount > 1
            onTriggered: root.desktopCall("removeDesktop", "(s)", [desktopInfo.desktopIds[root.desktopCount - 1]])
        },
        PlasmaCore.Action {
            text: i18n("Configure Virtual Desktops…")
            visible: root.canManageDesktops
            onTriggered: KCM.KCMLauncher.openSystemSettings(Qt.platform.pluginName.includes("wayland")
                ? "kcm_kwin_virtualdesktops" : "kcm_kwin_virtualdesktops_x11")
        }
    ]

    TaskManager.VirtualDesktopInfo {
        id: desktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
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

    function withAlpha(color: color, alpha: real): color {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    function sanitize(input: string): string {
        // Based on QQuickStyledTextPrivate::parseEntity
        const table = {
            '>': '&gt;',
            '<': '&lt;',
            '&': '&amp;',
            "'": '&apos;',
            '"': '&quot;',
            '\u00a0': '&nbsp;',
        };
        return input.replace(/[<>&'"\u00a0]/g, c => table[c]);
    }

    function generateWindowList(windows) {
        // If we have 5 windows, show all of them; otherwise cap the list at 4
        // and add a hint about the remaining ones.
        const maximum = windows.length === 5 ? 5 : 4;

        let text = "<ul><li>"
            + windows.slice(0, maximum).map(sanitize).join("</li><li>")
            + "</li></ul>";

        if (windows.length > maximum) {
            text += i18ncp("@info:tooltip overflow label", "…and %1 other window", "…and %1 other windows", windows.length - maximum);
        }

        return text;
    }

    function desktopCall(member, signature, args) {
        DBus.SessionBus.asyncCall({
            service: kwinDesktops.service,
            path: kwinDesktops.path,
            iface: kwinDesktops.iface,
            member: member,
            signature: signature,
            arguments: args,
        });
    }

    function toggleShowDesktop() {
        DBus.SessionBus.asyncCall({
            service: "org.kde.plasmashell",
            path: "/PlasmaShell",
            iface: "org.kde.PlasmaShell",
            member: "toggleDashboard",
        });
    }

    function switchToDesktop(desktopId) {
        if (desktopId === currentDesktopId) {
            if (currentDesktopSelected === "showDesktop") {
                toggleShowDesktop();
            }
            return;
        }
        kwinDesktops.properties.current = desktopId;
    }

    WheelNavigation {
        id: navigation
        onPageRequested: index => root.switchToDesktop(desktopInfo.desktopIds[index])
    }

    function handleWheel(wheel) {
        if (!wheelNavigation || desktopCount === 0) {
            wheel.accepted = false;
            return;
        }
        navigation.scroll(wheel.angleDelta.y || wheel.angleDelta.x, currentIndex, desktopCount, wrapPage);
    }

    Item {
        id: representation
        anchors.fill: parent

        property Item dragTarget

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: wheel => root.handleWheel(wheel)
        }

        readonly property real cellWidth: Math.max(1, Math.floor((width - root.spacing * (root.layoutColumns - 1)) / root.layoutColumns))
        readonly property real cellHeight: Math.max(1, Math.floor((height - root.spacing * (root.layoutRows - 1)) / root.layoutRows))

        Grid {
            id: grid
            anchors.fill: parent
            columns: root.layoutColumns
            spacing: root.spacing

            Repeater {
                model: root.desktopCount

                PlasmaCore.ToolTipArea {
                    id: cell

                    required property int index

                    readonly property string desktopId: desktopInfo.desktopIds[index]
                    readonly property string desktopName: desktopInfo.desktopNames[index] || i18n("Desktop %1", index + 1)
                    readonly property bool isCurrent: desktopId === root.currentDesktopId

                    width: representation.cellWidth
                    height: representation.cellHeight
                    mainText: desktopName
                    textFormat: Text.RichText
                    active: root.showToolTips

                    function updateSubTextIfNeeded() {
                        if (!containsMouse) {
                            return;
                        }

                        let text = "";
                        const visibleWindows = [];
                        const minimizedWindows = [];

                        for (let i = 0; i < windowRepeater.count; ++i) {
                            const window = windowRepeater.itemAt(i);
                            if (window && window.isWindow && window.matchesFilters) {
                                if (window.minimized) {
                                    minimizedWindows.push(window.display);
                                } else {
                                    visibleWindows.push(window.display);
                                }
                            }
                        }

                        if (visibleWindows.length === 1) {
                            text += visibleWindows[0];
                        } else if (visibleWindows.length > 1) {
                            text += i18ncp("@info:tooltip start of list", "%1 Window:", "%1 Windows:", visibleWindows.length)
                                + root.generateWindowList(visibleWindows);
                        }

                        if (visibleWindows.length && minimizedWindows.length) {
                            if (visibleWindows.length === 1) {
                                text += "<br>";
                            }
                            text += "<br>";
                        }

                        if (minimizedWindows.length > 0) {
                            text += i18ncp("@info:tooltip", "%1 Minimized Window:", "%1 Minimized Windows:", minimizedWindows.length)
                                + root.generateWindowList(minimizedWindows);
                        }

                        if (text.length) {
                            text = "<style>ul { margin: 0; }</style>" + text;
                        }

                        subText = text;
                    }

                    onContainsMouseChanged: updateSubTextIfNeeded()

                    Rectangle {
                        anchors.fill: parent
                        radius: root.cornerRadius
                        color: cell.isCurrent
                            ? root.withAlpha(root.currentColor, root.currentColor.a * root.currentDesktopOpacity / 100)
                            : root.withAlpha(root.backgroundColor, root.backgroundColor.a * root.desktopOpacity / 100)
                        border.width: root.borderWidth
                        border.color: cellMouseArea.containsMouse || dropArea.containsDrag || representation.dragTarget === cell
                            ? root.hoverBorderColor : root.borderColor
                    }

                    DropArea {
                        id: dropArea
                        anchors.fill: parent

                        Timer {
                            interval: 1000
                            running: dropArea.containsDrag && !cell.isCurrent
                            onTriggered: root.switchToDesktop(cell.desktopId)
                        }
                    }

                    MouseArea {
                        id: cellMouseArea

                        anchors.fill: parent
                        hoverEnabled: true
                        activeFocusOnTab: true
                        acceptedButtons: Qt.LeftButton

                        onClicked: root.switchToDesktop(cell.desktopId)
                        onWheel: wheel => root.handleWheel(wheel)

                        Accessible.name: cell.desktopName
                        Accessible.description: i18n("Switch to %1", cell.desktopName)
                        Accessible.role: Accessible.Button

                        Keys.onPressed: event => {
                            switch (event.key) {
                            case Qt.Key_Space:
                            case Qt.Key_Enter:
                            case Qt.Key_Return:
                            case Qt.Key_Select:
                                root.switchToDesktop(cell.desktopId);
                                break;
                            }
                        }
                    }

                    TaskManager.TasksModel {
                        id: cellTasks

                        virtualDesktop: cell.desktopId
                        activity: activityInfo.currentActivity
                        filterByVirtualDesktop: true
                        filterByActivity: true
                        filterByScreen: root.showOnlyCurrentScreen
                        screenGeometry: root.screenGeometry
                        groupMode: TaskManager.TasksModel.GroupDisabled
                        sortMode: TaskManager.TasksModel.SortDisabled
                    }

                    Item {
                        id: clipRect

                        anchors.fill: parent
                        anchors.margins: root.borderWidth + 1
                        clip: true

                        Repeater {
                            id: windowRepeater
                            model: cellTasks

                            onCountChanged: cell.updateSubTextIfNeeded()

                            delegate: Rectangle {
                                id: windowRect

                                required property string display
                                required property var model
                                required property var decoration
                                required property int index

                                // These can't be required due to their role names
                                readonly property bool isWindow: model.IsWindow
                                readonly property rect geometry: model.Geometry
                                readonly property bool minimized: model.IsMinimized
                                readonly property bool isActive: model.IsActive
                                readonly property int stackingOrder: model.StackingOrder
                                readonly property bool demandsAttention: model.IsDemandingAttention
                                readonly property bool matchesDesktop: {
                                    if (model.IsOnAllVirtualDesktops) {
                                        return true;
                                    }
                                    const desktops = model.VirtualDesktops;
                                    return !desktops || desktops.length === 0 || desktops.indexOf(cell.desktopId) !== -1;
                                }
                                readonly property bool matchesActivity: {
                                    const activities = model.Activities;
                                    return !activities || activities.length === 0
                                        || activities.indexOf(activityInfo.currentActivity) !== -1
                                        || activities.indexOf("00000000-0000-0000-0000-000000000000") !== -1;
                                }
                                readonly property bool matchesScreen: {
                                    if (!root.showOnlyCurrentScreen) {
                                        return true;
                                    }
                                    const geometry = model.ScreenGeometry;
                                    if (!geometry) {
                                        return true;
                                    }
                                    const screen = root.screenGeometry;
                                    return geometry.x === screen.x && geometry.y === screen.y
                                        && geometry.width === screen.width && geometry.height === screen.height;
                                }
                                readonly property bool matchesFilters: matchesDesktop && matchesActivity && matchesScreen
                                readonly property int effectiveIconSize: {
                                    const configured = root.iconSize;
                                    const available = Math.max(0, Math.min(width, height) - 2 * (root.windowBorderWidth + 1));
                                    if (configured > 0) {
                                        return Math.min(configured, available);
                                    }
                                    return Math.max(8, Math.min(Kirigami.Units.iconSizes.small, available));
                                }

                                x: matchesFilters ? Math.round((geometry.x - root.sourceGeometry.x) * clipRect.width / root.sourceWidth) : 0
                                y: matchesFilters ? Math.round((geometry.y - root.sourceGeometry.y) * clipRect.height / root.sourceHeight) : 0
                                width: matchesFilters ? Math.max(1, Math.round(geometry.width * clipRect.width / root.sourceWidth)) : 0
                                height: matchesFilters ? Math.max(1, Math.round(geometry.height * clipRect.height / root.sourceHeight)) : 0
                                z: 1 + (stackingOrder || 0)
                                visible: isWindow && matchesFilters && !minimized && (root.showWindowOutlines || root.showWindowIcons)
                                opacity: windowMouseArea.pressed ? 0.6 : 1
                                radius: root.windowRadius
                                color: root.showWindowOutlines
                                    ? (root.useThemeColors
                                        ? root.withAlpha(Kirigami.Theme.textColor, isActive
                                            ? (cell.isCurrent ? 0.6 : 0.5)
                                            : (cell.isCurrent ? 0.35 : 0.17))
                                        : root.withAlpha(isActive ? root.activeWindowColor : root.windowColor,
                                            (isActive ? root.activeWindowOpacity : root.windowOpacity) / 100))
                                    : "transparent"
                                border.width: root.showWindowOutlines
                                    ? (demandsAttention ? 2 : root.windowBorderWidth)
                                    : 0
                                border.color: demandsAttention
                                    ? Kirigami.Theme.neutralTextColor
                                    : (root.useThemeColors
                                        ? (isActive ? Kirigami.Theme.textColor : root.withAlpha(Kirigami.Theme.textColor, 0.5))
                                        : root.windowBorderColor)

                                Kirigami.Icon {
                                    anchors.centerIn: parent
                                    visible: root.iconsInWindows
                                    width: windowRect.effectiveIconSize
                                    height: width
                                    source: windowRect.decoration
                                    roundToIconSize: false
                                    animated: false
                                }

                                MouseArea {
                                    id: windowMouseArea

                                    property point pressPoint

                                    anchors.fill: parent
                                    preventStealing: true

                                    onPressed: mouse => pressPoint = mapToItem(root, mouse.x, mouse.y)

                                    onPositionChanged: mouse => {
                                        if (pressed) {
                                            const point = mapToItem(grid, mouse.x, mouse.y);
                                            representation.dragTarget = grid.childAt(point.x, point.y);
                                        }
                                    }

                                    onReleased: mouse => {
                                        representation.dragTarget = null;
                                        const released = mapToItem(root, mouse.x, mouse.y);
                                        const dx = released.x - pressPoint.x;
                                        const dy = released.y - pressPoint.y;
                                        const threshold = Math.max(4, Kirigami.Units.gridUnit / 2);

                                        if (dx * dx + dy * dy < threshold * threshold) {
                                            cellMouseArea.clicked(mouse);
                                            return;
                                        }

                                        const point = mapToItem(grid, mouse.x, mouse.y);
                                        const target = grid.childAt(point.x, point.y);
                                        if (target?.desktopId && target !== cell && !windowRect.model.IsOnAllVirtualDesktops) {
                                            cellTasks.requestVirtualDesktops(cellTasks.makeModelIndex(windowRect.index), [target.desktopId]);
                                        }
                                    }

                                    onCanceled: representation.dragTarget = null
                                }

                                onMinimizedChanged: cell.updateSubTextIfNeeded()
                                onDisplayChanged: cell.updateSubTextIfNeeded()
                            }
                        }
                    }

                    Text {
                        anchors.fill: parent
                        anchors.margins: 2 + root.borderWidth
                        z: 2
                        visible: root.display === "number" || root.display === "text"
                        text: root.display === "number"
                            ? String(cell.index + 1)
                            : (desktopInfo.desktopNames[cell.index] || String(cell.index + 1))
                        color: cell.isCurrent ? root.currentTextColor : root.textColor
                        font: root.fontSize > 0
                            ? Qt.font({ family: Kirigami.Theme.smallFont.family, pixelSize: root.fontSize })
                            : Kirigami.Theme.smallFont
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Flow {
                        anchors.fill: parent
                        anchors.margins: 2 + root.borderWidth
                        z: 2
                        spacing: 2
                        visible: root.display === "icons" && !root.showWindowOutlines

                        Repeater {
                            model: cellTasks

                            Kirigami.Icon {
                                required property var model
                                required property var decoration

                                readonly property int iconSize: Math.max(8, Math.min(Kirigami.Units.iconSizes.small, cell.height - 4 - 2 * root.borderWidth, cell.width - 4 - 2 * root.borderWidth))
                                visible: model.IsWindow
                                width: model.IsWindow ? iconSize : 0
                                height: width
                                source: decoration
                            }
                        }
                    }
                }
            }
        }
    }
}
