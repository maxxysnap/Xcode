//
//  First_ProjectTests.swift
//  First_ProjectTests
//
//  Created by Max on 17/2/2569 BE.
//

import XCTest
@testable import First_Project

final class GameModelTests: XCTestCase {

    func testFlapSetsPositiveVelocity() {
        let game = GameModel(worldWidth: 360, worldHeight: 640)
        game.flap()
        XCTAssertTrue(game.birdVelocity > 0)
    }

    func testTickAppliesGravity() {
        let game = GameModel(worldWidth: 360, worldHeight: 640)
        game.flap()
        let v0 = game.birdVelocity
        game.tick(dt: 0.1)
        XCTAssertTrue(game.birdVelocity < v0)
    }

    func testResetClearsGameOverAndScore() {
        let game = GameModel(worldWidth: 360, worldHeight: 640)
        game.flap()
        game.tick(dt: 0.5)
        game.reset()
        XCTAssertEqual(game.score, 0)
        XCTAssertFalse(game.isGameOver)
    }

    func testGameOverWhenHitsGround() {
        let game = GameModel(worldWidth: 360, worldHeight: 200)
        // Let it fall with ticks until it hits ground
        for _ in 0..<300 {
            game.tick(dt: 1.0 / 60.0)
            if game.isGameOver { break }
        }
        XCTAssertTrue(game.isGameOver)
    }
}
