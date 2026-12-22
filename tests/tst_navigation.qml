import QtTest
import "../contents/ui"

TestCase {
    name: "WheelNavigation"

    WheelNavigation {
        id: navigation
    }

    SignalSpy {
        id: requests
        target: navigation
        signalName: "pageRequested"
    }

    function init() {
        navigation.remainder = 0;
        requests.clear();
    }

    function test_partialNotches() {
        navigation.scroll(80, 2, 4, false);
        navigation.scroll(-20, 2, 4, false);
        compare(requests.count, 0);
        navigation.scroll(60, 2, 4, false);
        compare(requests.count, 1);
        compare(requests.signalArguments[0][0], 1);
    }

    function test_clamp() {
        navigation.scroll(120, 0, 4, false);
        navigation.scroll(-120, 3, 4, false);
        compare(requests.count, 0);
        navigation.scroll(-360, 1, 4, false);
        compare(requests.count, 1);
        compare(requests.signalArguments[0][0], 3);
    }

    function test_wrap() {
        navigation.scroll(240, 0, 4, true);
        navigation.scroll(-120, 3, 4, true);
        navigation.scroll(480, 0, 4, true);
        compare(requests.count, 2);
        compare(requests.signalArguments[0][0], 2);
        compare(requests.signalArguments[1][0], 0);
    }
}
