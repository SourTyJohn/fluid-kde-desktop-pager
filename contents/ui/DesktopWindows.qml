import QtQuick

Repeater {
    required property bool current
    required property bool dimEmptyDesktops

    readonly property bool dimmed: {
        if (!dimEmptyDesktops || current) {
            return false;
        }
        // Minimized windows still occupy a desktop, even when their icons are hidden.
        for (let i = 0; i < count; ++i) {
            if (itemAt(i)?.matchesFilters) {
                return false;
            }
        }
        return true;
    }
}
