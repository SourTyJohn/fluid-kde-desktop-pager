import QtQuick

QtObject {
    required property bool vertical
    required property real thickness
    required property real screenAspect
    required property int columns
    required property int rows
    required property int spacing

    // Only the panel thickness is fixed. Request extra length for the gaps.
    readonly property int across: vertical ? columns : rows
    readonly property int along: vertical ? rows : columns
    readonly property int cellThickness: Math.max(1, Math.floor((thickness - spacing * (across - 1)) / across))
    readonly property int cellLength: Math.max(1, Math.round(vertical ? cellThickness / screenAspect : cellThickness * screenAspect))
    readonly property int cellWidth: vertical ? cellThickness : cellLength
    readonly property int cellHeight: vertical ? cellLength : cellThickness
    readonly property int length: along * cellLength + (along - 1) * spacing
}
