import SwiftUI
import Combine

struct FlappyGameView: View {
    @StateObject private var game = GameModel()
    @AppStorage("highScore") private var highScore = 0

    private let fps: Double = 60
    private var timer: Timer.TimerPublisher {
        Timer.publish(every: 1.0 / fps, on: .main, in: .common)
    }

    var body: some View {
        VStack(spacing: 12) {
            header

            ZStack {
                // Sky background
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.22),
                                Color.cyan.opacity(0.14),
                                Color.white
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.black.opacity(0.06), lineWidth: 1)
                    )

                // Subtle clouds
                cloud(x: game.worldWidth * 0.25, y: game.worldHeight * 0.18, scale: 1.0, opacity: 0.22)
                cloud(x: game.worldWidth * 0.72, y: game.worldHeight * 0.28, scale: 0.85, opacity: 0.16)
                cloud(x: game.worldWidth * 0.55, y: game.worldHeight * 0.12, scale: 0.70, opacity: 0.14)

                // Pipes
                pipesLayer

                // Ground strip
                Rectangle()
                    .fill(Color.green.opacity(0.25))
                    .frame(height: 46)
                    .frame(maxWidth: .infinity)
                    .position(x: game.worldWidth / 2, y: game.worldHeight - 23)

                // Bird
                birdView
                    .position(x: game.worldWidth * 0.30, y: uiY(game.birdY))

                // Score + High Score badge
                VStack(alignment: .leading, spacing: 6) {
                    scoreBadge

                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                        Text("High: \(highScore)")
                            .font(.caption)
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.82))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.black.opacity(0.05), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 4)
                }

                // Game over overlay
                if game.isGameOver {
                    gameOverOverlay
                }
            }
            .frame(width: game.worldWidth, height: game.worldHeight)
            .contentShape(Rectangle())
            .onTapGesture { game.flap() }
            .onReceive(timer.autoconnect()) { _ in
                let oldScore = game.score
                game.tick(dt: 1.0 / fps)
                if game.score > highScore {
                    highScore = game.score
                }
            }

            controls
        }
        .padding()
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("Flappy Lite")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text("Tap the game area to flap • Avoid the pipes")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button {
                game.flap()
            } label: {
                Label("Flap", systemImage: "hand.tap")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(game.isGameOver)

            Button(role: .destructive) {
                game.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: 420)
    }

    private var pipesLayer: some View {
        let pipeWidth: Double = 60
        let gapCenter = game.gapCenterY
        let gap = game.gapHeight

        let gapTop = gapCenter + gap / 2
        let gapBottom = gapCenter - gap / 2

        // Model Y is up; UI Y is down. Convert heights accordingly.
        let topPipeHeight = max(0, game.worldHeight - gapTop)
        let bottomPipeHeight = max(0, gapBottom)

        let x = game.pipeX

        return ZStack {
            // Top pipe (from top down)
            pipeShape()
                .frame(width: pipeWidth, height: topPipeHeight)
                .position(x: x + pipeWidth / 2, y: topPipeHeight / 2)

            // Bottom pipe (from gapBottom to bottom)
            pipeShape()
                .frame(width: pipeWidth, height: bottomPipeHeight)
                .position(x: x + pipeWidth / 2, y: game.worldHeight - bottomPipeHeight / 2)
        }
    }

    private func pipeShape() -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.green.opacity(0.92),
                        Color.green.opacity(0.62)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.black.opacity(0.10), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
    }

    private var birdView: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.95), Color.yellow.opacity(0.80)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 34, height: 34)
                .overlay(
                    Circle().stroke(Color.black.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 6)

            // Eye
            Circle()
                .fill(Color.white.opacity(0.95))
                .frame(width: 10, height: 10)
                .offset(x: 7, y: -3)
                .overlay(
                    Circle()
                        .fill(Color.black.opacity(0.75))
                        .frame(width: 4, height: 4)
                        .offset(x: 7, y: -3)
                )

            // Beak
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color.red.opacity(0.75))
                .frame(width: 10, height: 6)
                .offset(x: 18, y: 3)
        }
        // Tilt slightly based on velocity for feel
        .rotationEffect(.degrees(max(-25, min(25, game.birdVelocity / 18))))
        .animation(.spring(response: 0.15, dampingFraction: 0.85), value: game.birdVelocity)
    }

    private var scoreBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "flag.checkered")
                .font(.headline)
            Text("\(game.score)")
                .font(.headline)
                .monospacedDigit()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.86))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
        .position(x: 70, y: 36)
    }

    private var gameOverOverlay: some View {
        VStack(spacing: 10) {
            Text("Game Over")
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text("Score: \(game.score)")
                .font(.headline)
                .monospacedDigit()

            Button {
                game.reset()
            } label: {
                Label("Play Again", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: 220)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 12)
        .frame(width: game.worldWidth, height: game.worldHeight)
        .background(Color.black.opacity(0.18))
    }

    private func cloud(x: Double, y: Double, scale: Double, opacity: Double) -> some View {
        HStack(spacing: -10) {
            Circle().frame(width: 34, height: 34)
            Circle().frame(width: 44, height: 44)
            Circle().frame(width: 30, height: 30)
        }
        .foregroundStyle(Color.white.opacity(opacity))
        .scaleEffect(scale)
        .position(x: x, y: y)
    }

    private func uiY(_ modelY: Double) -> Double {
        game.worldHeight - modelY
    }
}
