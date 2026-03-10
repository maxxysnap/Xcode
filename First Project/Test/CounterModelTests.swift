//
//  CounterModelTests.swift
//  First Project
//
//  Created by Max on 17/2/2569 BE.
//

import XCTest
@testable import First_Project

final class CounterModelTests: XCTestCase {

    func testInitialValueIsZero() {
        let model = CounterModel()
        XCTAssertEqual(model.value, 0)
    }

    func testIncrement() {
        let model = CounterModel()
        model.increment()
        XCTAssertEqual(model.value, 1)
    }

    func testDecrement() {
        let model = CounterModel()
        model.decrement()
        XCTAssertEqual(model.value, -1)
    }

    func testReset() {
        let model = CounterModel()
        model.increment()
        model.increment()
        model.reset()
        XCTAssertEqual(model.value, 0)
    }

    func testIsEven() {
        let model = CounterModel()
        XCTAssertTrue(model.isEven())
        model.increment()
        XCTAssertFalse(model.isEven())
    }
}
//
//  CounterModelTests.swift
//  First Project
//
//  Created by Max on 17/2/2569 BE.
//

