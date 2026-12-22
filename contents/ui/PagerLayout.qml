import QtQuick

QtObject {
    required property bool vertical
    required property real thickness
    required property real screenAspect
    required property int columns
    required property int rows
    required property int spacing
    property bool dynamicWidth: false

    // Only the panel thickness is fixed. Request extra length for the gaps.
    readonly property int across: vertical ? columns : rows
    readonly property int along: vertical ? rows : columns
    readonly property int cellThickness: Math.max(1, Math.floor((thickness - spacing * (across - 1)) / across))
    readonly property int cellLength: Math.max(1, Math.round(vertical ? cellThickness / screenAspect : cellThickness * screenAspect))
    readonly property int cellWidth: vertical ? cellThickness : cellLength
    readonly property int cellHeight: vertical ? cellLength : cellThickness
    readonly property int length: along * cellLength + (along - 1) * spacing

    function widthForContent(contentWidth: real, margin: int, iconSlotWidth: real): int {
        // A vertical panel fixes the available width.
        if (!dynamicWidth || vertical || contentWidth <= 0) {
            return cellWidth;
        }
        // Keep the space around the first icon as the row grows.
        const padding = iconSlotWidth > 0 ? Math.max(2 * margin, cellWidth - iconSlotWidth) : 2 * margin;
        return Math.max(cellWidth, Math.ceil(contentWidth + padding));
    }
}
