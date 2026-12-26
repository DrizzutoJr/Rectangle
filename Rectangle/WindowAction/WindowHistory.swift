/// WindowHistory.swift

import Foundation

class WindowHistory {
    
    var restoreRects = [CGWindowID: CGRect]() // the last window frame that the user positioned
    
    var lastRectangleActions = [CGWindowID: RectangleAction]() // the last window frame that this app positioned
    
    var preMaximizeRects = [CGWindowID: CGRect]() // the normalized window frame right before this app last maximized / almost maximized it

    var previousRects = [CGWindowID: [CGRect]]() // the frames a window had before each of this app's actions, newest last (Restore Last)

    static let maxPreviousRects = 20

    /// Remembers the frame a window has right before an action moves it, so Restore Last can return to it.
    /// A frame equal to the newest one is not remembered again.
    func recordPreviousRect(_ rect: CGRect, for windowId: CGWindowID) {
        guard !rect.isNull, !rect.isEmpty else { return }
        var rects = previousRects[windowId] ?? []
        guard !Self.isSameFrame(rects.last, rect) else { return }
        rects.append(rect)
        if rects.count > Self.maxPreviousRects {
            rects.removeFirst(rects.count - Self.maxPreviousRects)
        }
        previousRects[windowId] = rects
    }

    /// Takes the newest remembered frame that differs from the window's current one.
    /// Frames equal to the current one are dropped, since returning to them would not move the window.
    /// - Returns: nil when there is no earlier frame to return to
    func popPreviousRect(for windowId: CGWindowID, currentRect: CGRect) -> CGRect? {
        guard var rects = previousRects[windowId] else { return nil }
        defer { previousRects[windowId] = rects.isEmpty ? nil : rects }
        while let rect = rects.popLast() {
            if !Self.isSameFrame(rect, currentRect) { return rect }
        }
        return nil
    }

    /// Apps round frames, so frames within a point of each other count as the same.
    private static func isSameFrame(_ a: CGRect?, _ b: CGRect) -> Bool {
        guard let a else { return false }
        return abs(a.minX - b.minX) <= 1 && abs(a.minY - b.minY) <= 1
            && abs(a.width - b.width) <= 1 && abs(a.height - b.height) <= 1
    }

    func recordAction(windowId: CGWindowID?,
                      resultingRect: CGRect,
                      action: WindowAction,
                      subAction: SubWindowAction?,
                      incrementCount: Bool = true) {
        guard let windowId else { return }
        let newCount: Int
        if let lastRectangleAction = lastRectangleActions[windowId],
           lastRectangleAction.action == action {
            newCount = incrementCount ? lastRectangleAction.count + 1 : lastRectangleAction.count
        } else {
            newCount = 1
        }

        lastRectangleActions[windowId] = RectangleAction(
            action: action,
            subAction: subAction,
            rect: resultingRect,
            count: newCount
        )
    }
}
