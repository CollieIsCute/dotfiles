ObjC.import('CoreGraphics')

function bounds(id) {
    const info = $.CGWindowListCopyWindowInfo($.kCGWindowListOptionIncludingWindow, Number(id))
    const window = ObjC.castRefToObject(info).firstObject
    if (!window.isNil()) return ObjC.deepUnwrap(window.objectForKey('kCGWindowBounds'))
}

function contains(rect, point) {
    return point.x >= rect.X && point.x < rect.X + rect.Width &&
           point.y >= rect.Y && point.y < rect.Y + rect.Height
}

function midpoints(start, size, edges) {
    const end = start + size
    const cuts = edges.filter(edge => start < edge && edge < end)
    const sorted = [start, ...new Set(cuts.sort((a, b) => a - b)), end]
    return sorted.slice(1).map((edge, i) => (sorted[i] + edge) / 2)
}

function destination(target, covers, mouse) {
    const clear = point => !covers.some(rect => contains(rect, point))
    if (contains(target, mouse) && clear(mouse)) return

    const center = { x: target.X + target.Width / 2, y: target.Y + target.Height / 2 }
    if (clear(center)) return center

    const xs = midpoints(target.X, target.Width, covers.flatMap(r => [r.X, r.X + r.Width]))
    const ys = midpoints(target.Y, target.Height, covers.flatMap(r => [r.Y, r.Y + r.Height]))
    for (const x of xs) {
        for (const y of ys) {
            if (clear({ x, y })) return { x, y }
        }
    }
    return center
}

function run() {
    const app = Application.currentApplication()
    app.includeStandardAdditions = true
    const snapshot = app.doShellScript(
        `aerospace eval 'echo -- %{window-id-native} && list-windows --workspace focused --format "%{window-id-native} %{window-layout}" || move-mouse monitor-lazy-center'`,
        { alteringLineEndings: false }
    ).trim()
    if (!snapshot) return

    const [focused, ...entries] = snapshot.split('\n')
    const target = bounds(focused)
    if (!target) return
    const covers = entries.map(line => line.split(' '))
        .filter(([id, layout]) => layout === 'floating' && id !== focused)
        .map(([id]) => bounds(id))
        .filter(Boolean)

    const point = destination(target, covers, $.CGEventGetLocation($.CGEventCreate(null)))
    // AeroSpace's move-mouse posts a mouseMoved event that can change focus.
    if (point) $.CGWarpMouseCursorPosition(point)
}
