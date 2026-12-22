import QtTest
import "../contents/ui"

TestCase {
    name: "PagerLayout"

    PagerLayout {
        id: layout
        vertical: false
        thickness: 22
        screenAspect: 16 / 9
        columns: 5
        rows: 1
        spacing: 2
    }

    function test_spacing_data() {
        return [
            { tag: "horizontal", vertical: false, count: 5 },
            { tag: "vertical", vertical: true, count: 5 },
            { tag: "single desktop", vertical: false, count: 1 },
        ];
    }

    function test_spacing(data) {
        layout.vertical = data.vertical;
        layout.columns = data.vertical ? 1 : data.count;
        layout.rows = data.vertical ? data.count : 1;
        layout.spacing = 0;
        const width = layout.cellWidth;
        const height = layout.cellHeight;
        const length = layout.length;
        layout.spacing = 6;
        compare(layout.cellWidth, width);
        compare(layout.cellHeight, height);
        compare(layout.length, length + 6 * (data.count - 1));
    }
}
