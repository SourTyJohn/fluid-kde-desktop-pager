import QtQuick

QtObject {
    property int remainder: 0
    signal pageRequested(int index)

    function scroll(delta: int, current: int, count: int, wrap: bool) {
        // Qt reports 120 angle units per wheel notch, often split across events.
        const total = remainder + delta;
        const steps = Math.trunc(total / 120);
        remainder = total % 120;
        const next = current - steps;
        const target = wrap ? ((next % count) + count) % count : Math.max(0, Math.min(next, count - 1));
        if (target !== current) {
            pageRequested(target);
        }
    }
}
