/*
    SPDX-FileCopyrightText: 2026 Pager Widget Contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    property alias cfg_wheelNavigation: wheelNavigation.checked
    property alias cfg_wrapPage: wrapPage.checked
    property alias cfg_showOnlyCurrentScreen: showOnlyCurrentScreen.checked
    property alias cfg_showToolTips: showToolTips.checked
    property alias cfg_currentDesktopSelected: currentDesktopSelectedComboBox.currentValue

    Kirigami.FormLayout {
        PlasmaComponents3.CheckBox {
            id: wheelNavigation
            Kirigami.FormData.label: i18n("Navigation:")
            text: i18n("Switch desktops with the mouse wheel")
        }

        PlasmaComponents3.CheckBox {
            id: wrapPage
            Kirigami.FormData.label: ""
            text: i18n("Mouse wheel navigation wraps around")
        }

        PlasmaComponents3.CheckBox {
            id: showOnlyCurrentScreen
            Kirigami.FormData.label: i18n("Windows:")
            text: i18n("Show only windows on the current screen")
        }

        PlasmaComponents3.CheckBox {
            id: showToolTips
            Kirigami.FormData.label: i18n("Tooltips:")
            text: i18n("Show window list on hover")
        }

        PlasmaComponents3.ComboBox {
            id: currentDesktopSelectedComboBox
            Kirigami.FormData.label: i18n("Selecting current desktop:")
            textRole: "text"
            valueRole: "value"
            model: [
                { value: "doNothing", text: i18n("Does nothing") },
                { value: "showDesktop", text: i18n("Shows the desktop") }
            ]
        }
    }
}
