//
//  KeyboardMatrixTests.swift
//  FAC_CommonTests
//

import Testing
@testable import FAC_Common

struct KeyboardMatrixTests {

    @Test func unmappedKeyHasNoCells() {
        let matrix = KeyboardMatrix([0: [.init(0xFD, 0)]])

        #expect(matrix.cells(for: 0) == [.init(0xFD, 0)])
        #expect(matrix.cells(for: 42).isEmpty)
    }

    @Test func tapHoldDefaultsToThreeFrames() {
        #expect(KeyboardMatrix([:]).minimumFrames == 3)
        #expect(KeyboardMatrix([:], minimumFrames: 5).minimumFrames == 5)
    }
}
