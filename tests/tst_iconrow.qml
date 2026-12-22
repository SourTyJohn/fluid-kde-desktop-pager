import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "WindowIconRow"
    when: windowShown
    visible: true

    ListModel { id: windows }

    PagerLayout {
        id: pager
        vertical: false
        thickness: 22
        screenAspect: 37 / 22
        columns: 2
        rows: 1
        spacing: 3
    }

    Grid {
        id: grid
        columns: pager.columns
        spacing: pager.spacing
        width: Math.max(pager.length, implicitWidth)

        Item {
            width: pager.widthForContent(row.implicitWidth, 3)
            height: pager.cellHeight

            WindowIconRow {
                id: row
                anchors.fill: parent
                anchors.margins: 3
                iconSize: 16
                tasks: windows
            }
        }

        Item {
            width: pager.cellWidth
            height: pager.cellHeight
        }
    }

    function init() {
        windows.clear();
        pager.dynamicWidth = false;
    }

    function test_dynamicWidth() {
        pager.dynamicWidth = true;
        windows.append({ IsWindow: true, decoration: "applications-other" });
        tryCompare(grid, "width", pager.length);
        for (let i = 0; i < 3; ++i) {
            windows.append({ IsWindow: true, decoration: "applications-other" });
        }
        tryCompare(grid, "width", 4 * 18 + 6 + pager.spacing + pager.cellWidth);
        const slots = row.children[0].visibleChildren.filter(item => item.decoration !== undefined);
        compare(slots.length, 4);
        for (const slot of slots) {
            compare(slot.children[0].width, 16);
        }
        pager.dynamicWidth = false;
        tryCompare(grid, "width", pager.length);
        pager.dynamicWidth = true;
        windows.remove(1, 3);
        tryCompare(grid, "width", pager.length);
    }

    function test_centeredRow() {
        const layout = row.children[0];
        for (let count = 1; count <= 5; ++count) {
            windows.append({ IsWindow: true, decoration: "applications-other" });
            waitForPolish(layout);
            const slots = layout.visibleChildren.filter(item => item.decoration !== undefined);
            compare(slots.length, count);
            let right = 0;
            let left = 0;
            for (const slot of slots) {
                const icon = slot.children[0];
                const pos = icon.mapToItem(row, 0, 0);
                verify(icon.width > 0);
                verify(pos.x >= right);
                verify(pos.y >= 0 && pos.y + icon.height <= row.height);
                fuzzyCompare(pos.y + icon.height / 2, row.height / 2, 0.5);
                if (slot === slots[0]) {
                    left = pos.x;
                }
                right = pos.x + icon.width;
                verify(right <= row.width);
            }
            fuzzyCompare(left, row.width - right, 1);
        }
    }
}
