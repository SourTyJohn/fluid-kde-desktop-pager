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

    property alias cfg_cornerRadius: cornerRadiusSpinBox.value
    property alias cfg_borderWidth: borderWidthSpinBox.value
    property alias cfg_display: displayComboBox.currentValue

    Kirigami.FormLayout {
        PlasmaComponents3.SpinBox {
            id: cornerRadiusSpinBox
            Kirigami.FormData.label: i18n("Corner radius:")
            from: 0
            to: 32
        }

        PlasmaComponents3.SpinBox {
            id: borderWidthSpinBox
            Kirigami.FormData.label: i18n("Border width:")
            from: 0
            to: 10
        }

        PlasmaComponents3.ComboBox {
            id: displayComboBox
            Kirigami.FormData.label: i18n("Display:")
            textRole: "text"
            valueRole: "value"
            model: [
                { value: "icons", text: i18n("Minimized window icons") },
                { value: "number", text: i18n("Desktop number") },
                { value: "text", text: i18n("Desktop name") }
            ]
        }
    }
}
