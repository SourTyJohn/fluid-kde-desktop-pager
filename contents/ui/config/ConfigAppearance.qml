/*
    SPDX-FileCopyrightText: 2026 Pager Widget Contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    property alias cfg_cornerRadius: cornerRadiusSpinBox.value
    property alias cfg_windowRadius: windowRadiusSpinBox.value
    property alias cfg_desktopOpacity: desktopOpacitySpinBox.value
    property alias cfg_currentDesktopOpacity: currentDesktopOpacitySpinBox.value
    property alias cfg_borderWidth: borderWidthSpinBox.value
    property alias cfg_spacing: spacingSpinBox.value
    property alias cfg_display: displayComboBox.currentValue
    property alias cfg_showWindowOutlines: showWindowOutlines.checked
    property alias cfg_showWindowIcons: showWindowIcons.checked
    property alias cfg_fontSize: fontSizeSpinBox.value
    property alias cfg_iconSize: iconSizeSpinBox.value
    property alias cfg_windowBorderWidth: windowBorderWidthSpinBox.value
    property alias cfg_windowOpacity: windowOpacitySpinBox.value
    property alias cfg_activeWindowOpacity: activeWindowOpacitySpinBox.value
    property alias cfg_useThemeColors: useThemeColors.checked
    property alias cfg_backgroundColor: backgroundColorButton.color
    property alias cfg_currentColor: currentColorButton.color
    property alias cfg_textColor: textColorButton.color
    property alias cfg_currentTextColor: currentTextColorButton.color
    property alias cfg_borderColor: borderColorButton.color
    property alias cfg_hoverBorderColor: hoverBorderColorButton.color
    property alias cfg_windowColor: windowColorButton.color
    property alias cfg_activeWindowColor: activeWindowColorButton.color
    property alias cfg_windowBorderColor: windowBorderColorButton.color

    Kirigami.FormLayout {
        PlasmaComponents3.ComboBox {
            id: displayComboBox
            Kirigami.FormData.label: i18n("Display:")
            textRole: "text"
            valueRole: "value"
            model: [
                { value: "none", text: i18n("No text") },
                { value: "number", text: i18n("Desktop number") },
                { value: "text", text: i18n("Desktop name") },
                { value: "icons", text: i18n("Application icons") }
            ]
        }

        PlasmaComponents3.CheckBox {
            id: showWindowOutlines
            Kirigami.FormData.label: i18n("Window outlines:")
            text: i18n("Show window outlines")
        }

        PlasmaComponents3.CheckBox {
            id: showWindowIcons
            Kirigami.FormData.label: ""
            text: i18n("Show application icons inside windows")
        }

        PlasmaComponents3.SpinBox {
            id: cornerRadiusSpinBox
            Kirigami.FormData.label: i18n("Corner radius:")
            from: 0
            to: 32
        }

        PlasmaComponents3.SpinBox {
            id: windowRadiusSpinBox
            Kirigami.FormData.label: i18n("Window corner radius:")
            from: 0
            to: 32
        }

        PlasmaComponents3.SpinBox {
            id: borderWidthSpinBox
            Kirigami.FormData.label: i18n("Border width:")
            from: 0
            to: 10
        }

        PlasmaComponents3.SpinBox {
            id: spacingSpinBox
            Kirigami.FormData.label: i18n("Spacing:")
            from: 0
            to: 32
        }

        PlasmaComponents3.SpinBox {
            id: windowBorderWidthSpinBox
            Kirigami.FormData.label: i18n("Window border width:")
            from: 0
            to: 10
        }

        PlasmaComponents3.SpinBox {
            id: fontSizeSpinBox
            Kirigami.FormData.label: i18n("Font size:")
            from: 0
            to: 48
            textFromValue: function(value) { return value === 0 ? i18n("Default") : i18n("%1 px", value); }
            valueFromText: function(text) { return parseInt(text) || 0; }
        }

        PlasmaComponents3.SpinBox {
            id: iconSizeSpinBox
            Kirigami.FormData.label: i18n("Icon size:")
            from: 0
            to: 128
            textFromValue: function(value) { return value === 0 ? i18n("Auto") : i18n("%1 px", value); }
            valueFromText: function(text) { return parseInt(text) || 0; }
        }

        component OpacitySpinBox: PlasmaComponents3.SpinBox {
            from: 0
            to: 100
            textFromValue: function(value) { return i18n("%1%", value); }
            valueFromText: function(text) { return parseInt(text) || 0; }
        }

        OpacitySpinBox {
            id: desktopOpacitySpinBox
            Kirigami.FormData.label: i18n("Desktop background opacity:")
        }

        OpacitySpinBox {
            id: currentDesktopOpacitySpinBox
            Kirigami.FormData.label: i18n("Current desktop background opacity:")
        }

        OpacitySpinBox {
            id: windowOpacitySpinBox
            Kirigami.FormData.label: i18n("Window opacity:")
        }

        OpacitySpinBox {
            id: activeWindowOpacitySpinBox
            Kirigami.FormData.label: i18n("Active window opacity:")
        }

        PlasmaComponents3.CheckBox {
            id: useThemeColors
            Kirigami.FormData.label: i18n("Colors:")
            text: i18n("Use theme colors")
        }

        KQuickControls.ColorButton {
            id: backgroundColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Background:")
        }

        KQuickControls.ColorButton {
            id: currentColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Current desktop:")
        }

        KQuickControls.ColorButton {
            id: textColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Text:")
        }

        KQuickControls.ColorButton {
            id: currentTextColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Current desktop text:")
        }

        KQuickControls.ColorButton {
            id: borderColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Border:")
        }

        KQuickControls.ColorButton {
            id: hoverBorderColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Hover border:")
        }

        KQuickControls.ColorButton {
            id: windowColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Window:")
        }

        KQuickControls.ColorButton {
            id: activeWindowColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Active window:")
        }

        KQuickControls.ColorButton {
            id: windowBorderColorButton
            enabled: !useThemeColors.checked
            Kirigami.FormData.label: i18n("Window border:")
        }
    }
}
