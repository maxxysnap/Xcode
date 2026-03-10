//
//  GameModel.swift
//  First_Project
//
//  Created by Max on 17/2/2569 BE.
//

import Foundation
import Combine

final class GameModel: ObservableObject {
    // World
    let worldWidth: Double
    let worldHeight: Double

    // Bird
    @Published private(set) var birdY: Double
    private(set) var birdX: Double
    @Published private(set) var birdVelocity: Double = 0

    // Pipe
    @Published private(set) var pipeX: Double
    @Published private(set) var gapCenterY: Double
    let gapHeight: Double

    // Score / state
    @Published private(set) var score: Int = 0
    @Published private(set) var isGameOver: Bool = false

    // Tunables
    private let gravity: Double = -900          // px/s^2 (down)
    private let flapVelocity: Double = 350       // px/s (up)
    private let pipeSpeed: Double = 220          // px/s (left)
    private let birdRadius: Double = 16
    private let pipeWidth: Double = 60

    private var passedPipe: Bool = false
    private var rng: RandomNumberGenerator

    init(
        worldWidth: Double = 360,
        worldHeight: Double = 640,
        gapHeight: Double = 180,
        rng: RandomNumberGenerator = SystemRandomNumberGenerator()
    ) {
        self.worldWidth = worldWidth
        self.worldHeight = worldHeight
        self.gapHeight = gapHeight
        self.rng = rng

        self.birdX = worldWidth * 0.30
        self.birdY = worldHeight * 0.55

        self.pipeX = worldWidth + 80
        self.gapCenterY = worldHeight * 0.55
    }

    func flap() {
        guard !isGameOver else { return }
        birdVelocity = flapVelocity
    }

    func reset() {
        isGameOver = false
        score = 0
        birdVelocity = 0
        birdY = worldHeight * 0.55
        pipeX = worldWidth + 80
        gapCenterY = worldHeight * 0.55
        passedPipe = false
    }

    /// Call this every frame (e.g., 1/60). dt is seconds.
    func tick(dt: Double) {
        guard !isGameOver else { return }

        // Bird physics
        birdVelocity += gravity * dt
        birdY += birdVelocity * dt

        // Move pipe
        pipeX -= pipeSpeed * dt

        // Respawn pipe when off-screen
        if pipeX < -pipeWidth {
            pipeX = worldWidth + 80
            gapCenterY = randomGapCenterY()
            passedPipe = false
        }

        // Score: when bird passes pipe center
        if !passedPipe && pipeX + pipeWidth / 2 < birdX {
            score += 1
            passedPipe = true
        }

        // Boundaries
        if birdY - birdRadius <= 0 || birdY + birdRadius >= worldHeight {
            isGameOver = true
            return
        }

        // Collision with pipes
        if checkCollision() {
            isGameOver = true
        }
    }

    private func checkCollision() -> Bool {
        // AABB-ish collision: if bird overlaps pipe X-range AND bird is outside the gap => collide
        let birdLeft = birdX - birdRadius
        let birdRight = birdX + birdRadius

        let pipeLeft = pipeX
        let pipeRight = pipeX + pipeWidth

        let overlapsX = birdRight > pipeLeft && birdLeft < pipeRight
        if !overlapsX { return false }

        let gapTop = gapCenterY + gapHeight / 2
        let gapBottom = gapCenterY - gapHeight / 2

        let birdTop = birdY + birdRadius
        let birdBottom = birdY - birdRadius

        let insideGap = birdTop < gapTop && birdBottom > gapBottom
        return !insideGap
    }

    private func randomGapCenterY() -> Double {
        // Keep gap safely inside screen
        let margin = gapHeight / 2 + 40
        let minY = margin
        let maxY = worldHeight - margin
        if minY >= maxY { return worldHeight / 2 }

        // Use a deterministic-friendly RNG (injectable)
        var localRng = rng
        let r = Double.random(in: minY...maxY, using: &localRng)
        rng = localRng
        return r
    }
}
