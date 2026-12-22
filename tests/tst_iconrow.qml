import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "WindowIconRow"
    when: windowShown
    visible: true

    ListModel { id: windows }

    WindowIconRow {
        id: row
        width: 31
        height: 16
        iconSize: 16
        tasks: windows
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
