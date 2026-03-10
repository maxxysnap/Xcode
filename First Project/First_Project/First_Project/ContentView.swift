import SwiftUI
struct ContentView: View {
    var body: some View {
        TabView {
            CounterScreen()
                .tabItem { Label("Counter", systemImage: "plusminus") }

            FlappyGameView()
                .tabItem { Label("Game", systemImage: "gamecontroller") }
        }
    }
}

private struct CounterScreen: View {
    @StateObject private var model = CounterModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.20),
                    Color.purple.opacity(0.14),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                VStack(spacing: 6) {
                    Text("CloudCounter")
                        .font(.system(size: 34, weight: .bold, design: .rounded))

                    Text("Tap + / − to change the count")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 10)

                VStack(spacing: 14) {
                    Text("\(model.value)")
                        .font(.system(size: 84, weight: .heavy, design: .rounded))
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.25, dampingFraction: 0.78), value: model.value)

                    HStack(spacing: 10) {
                        Image(systemName: model.isEven() ? "checkmark.seal.fill" : "circle.lefthalf.filled")
                            .font(.headline)
                        Text(model.isEven() ? "Even" : "Odd")
                            .font(.headline)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(model.isEven() ? Color.blue.opacity(0.20) : Color.yellow.opacity(0.28))
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(22)
                .background(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(Color.white.opacity(0.88))
                        .shadow(color: Color.black.opacity(0.08), radius: 18, x: 0, y: 10)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                )
                .padding(.horizontal, 18)

                HStack(spacing: 14) {
                    Button {
                        model.decrement()
                    } label: {
                        Label("Minus", systemImage: "minus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        model.increment()
                    } label: {
                        Label("Plus", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal, 18)

                Button(role: .destructive) {
                    model.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 18)

                Spacer(minLength: 8)
            }
            .padding(.top, 8)
        }
    }
}
