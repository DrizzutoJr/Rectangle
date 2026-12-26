//
//  RestoreLastTests.swift
//  RectangleTests
//
//  Pins the per-window frame history that backs the Restore Last action.
//

import XCTest
@testable import Rectangle

final class RestoreLastTests: XCTestCase {
    private let id: CGWindowID = 620_001
    private let otherId: CGWindowID = 620_002
    private var history = WindowHistory()

    override func setUp() {
        super.setUp()
        history = WindowHistory()
    }

    private func rect(_ x: CGFloat) -> CGRect {
        CGRect(x: x, y: 0, width: 400, height: 300)
    }

    func testPopsTheNewestFrameFirst() {
        history.recordPreviousRect(rect(10), for: id)
        history.recordPreviousRect(rect(20), for: id)

        XCTAssertEqual(history.popPreviousRect(for: id, currentRect: rect(30)), rect(20))
        XCTAssertEqual(history.popPreviousRect(for: id, currentRect: rect(20)), rect(10))
        XCTAssertNil(history.popPreviousRect(for: id, currentRect: rect(10)))
    }

    func testDoesNotRememberTheNewestFrameTwice() {
        history.recordPreviousRect(rect(10), for: id)
        history.recordPreviousRect(rect(10), for: id)

        XCTAssertEqual(history.previousRects[id]?.count, 1)
    }

    func testFramesWithinAPointCountAsTheSame() {
        history.recordPreviousRect(rect(10), for: id)
        history.recordPreviousRect(rect(10.5), for: id)

        XCTAssertEqual(history.previousRects[id]?.count, 1)
        XCTAssertNil(history.popPreviousRect(for: id, currentRect: rect(10.5)))
    }

    func testSkipsFramesEqualToTheCurrentOne() {
        history.recordPreviousRect(rect(10), for: id)
        history.recordPreviousRect(rect(20), for: id)
        history.recordPreviousRect(rect(30), for: id)

        XCTAssertEqual(history.popPreviousRect(for: id, currentRect: rect(30)), rect(20))
    }

    func testIgnoresFramesWithNoArea() {
        history.recordPreviousRect(.null, for: id)
        history.recordPreviousRect(.zero, for: id)

        XCTAssertNil(history.previousRects[id])
    }

    func testKeepsOnlyTheNewestFrames() {
        for index in 0..<(WindowHistory.maxPreviousRects + 5) {
            history.recordPreviousRect(rect(CGFloat(index) * 10), for: id)
        }

        XCTAssertEqual(history.previousRects[id]?.count, WindowHistory.maxPreviousRects)
        XCTAssertEqual(history.previousRects[id]?.first, rect(50))
    }

    func testWindowsHaveSeparateHistories() {
        history.recordPreviousRect(rect(10), for: id)

        XCTAssertNil(history.popPreviousRect(for: otherId, currentRect: rect(20)))
        XCTAssertEqual(history.popPreviousRect(for: id, currentRect: rect(20)), rect(10))
    }

    func testRestoreLastIsAnOrdinaryMenuAndShortcutAction() {
        XCTAssertTrue(WindowAction.active.contains(.restoreLast))
        XCTAssertEqual(WindowAction.restoreLast.name, "restoreLast")
        XCTAssertNotNil(WindowAction.restoreLast.displayName)
        XCTAssertFalse(WindowAction.restoreLast.excludedFromMenu)
        XCTAssertFalse(WindowAction.restoreLast.isDragSnappable)
        XCTAssertFalse(WindowAction.restoreLast.positionCycles)
        XCTAssertNil(WindowAction.restoreLast.spectacleDefault)
        XCTAssertNil(WindowAction.restoreLast.alternateDefault)
    }

    func testRestoreLastHasADistinctStableIdentity() {
        XCTAssertEqual(WindowAction.restoreLast.rawValue, 148)
        let others = WindowAction.active.filter { $0 != .restoreLast }
        XCTAssertFalse(others.contains { $0.rawValue == WindowAction.restoreLast.rawValue || $0.name == WindowAction.restoreLast.name })
    }
}
