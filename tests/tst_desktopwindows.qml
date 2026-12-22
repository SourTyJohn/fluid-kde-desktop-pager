import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "DesktopWindows"

    ListModel { id: tasks }

    DesktopWindows {
        id: windows
        current: false
        dimEmptyDesktops: false
        model: tasks

        delegate: Item {
            required property bool matchesFilters
            required property bool minimized
            visible: !minimized
        }
    }

    function test_dimOnlyEmptyInactiveDesktops() {
        compare(windows.dimmed, false);
        windows.dimEmptyDesktops = true;
        compare(windows.dimmed, true);
        windows.current = true;
        compare(windows.dimmed, false);
        windows.current = false;
        tasks.append({ matchesFilters: false, minimized: false });
        compare(windows.dimmed, true);
        tasks.append({ matchesFilters: true, minimized: true });
        compare(windows.dimmed, false);
        tasks.setProperty(1, "matchesFilters", false);
        compare(windows.dimmed, true);
        tasks.setProperty(0, "matchesFilters", true);
        compare(windows.dimmed, false);
        tasks.clear();
        compare(windows.dimmed, true);
    }
}
