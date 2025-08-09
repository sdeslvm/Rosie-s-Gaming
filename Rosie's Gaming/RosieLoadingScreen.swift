import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct RosieLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        RosieProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct RosieBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct RosieProgressBar: View {
    let value: Double
    @State private var waveOffset: CGFloat = 0
    @State private var bubbleOffset1: CGFloat = 0
    @State private var bubbleOffset2: CGFloat = 0
    @State private var bubbleOffset3: CGFloat = 0
    @State private var liquidShimmer: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background container
                liquidBackground(height: geometry.size.height)

                // Liquid progress with wave effect
                liquidProgress(in: geometry)
                    .clipShape(RoundedRectangle(cornerRadius: geometry.size.height / 2))

                // Floating bubbles
                floatingBubbles(in: geometry)
            }
        }
        .onAppear {
            startLiquidAnimations()
        }
    }

    private func liquidBackground(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color("#1A1A2E"),
                        Color("#16213E"),
                        Color("#0F0F23"),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color("#E94560").opacity(0.6),
                                Color("#F38BA8").opacity(0.4),
                                Color("#E94560").opacity(0.6),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: Color("#E94560").opacity(0.2), radius: 8, y: 0)
    }

    private func liquidProgress(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Main liquid fill
            liquidShape(width: width, height: height)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color("#FF6B9D"), location: 0.0),
                            .init(color: Color("#E94560"), location: 0.4),
                            .init(color: Color("#F38BA8"), location: 0.7),
                            .init(color: Color("#FF9F9B"), location: 1.0),
                        ]),
                        startPoint: UnitPoint(x: 0, y: 0),
                        endPoint: UnitPoint(x: 1, y: 1)
                    )
                )
                .shadow(color: Color("#E94560").opacity(0.8), radius: 6, y: 0)

            // Shimmer effect
            liquidShape(width: width, height: height)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.white.opacity(0.3 + liquidShimmer * 0.4),
                            Color("#FF6B9D").opacity(0.6),
                            Color.white.opacity(0.3 + liquidShimmer * 0.4),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .mask(liquidShape(width: width, height: height).frame(width: width, height: height))
        }
        .animation(.easeInOut(duration: 0.4), value: value)
    }

    private func liquidShape(width: CGFloat, height: CGFloat) -> LiquidWave {
        LiquidWave(
            progress: CGFloat(value),
            waveHeight: height * 0.15,
            offset: waveOffset
        )
    }

    private func floatingBubbles(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Bubble 1
            Circle()
                .fill(Color.white.opacity(0.6))
                .frame(width: height * 0.3, height: height * 0.3)
                .offset(x: bubbleOffset1, y: height * 0.1)
                .mask(
                    RoundedRectangle(cornerRadius: height / 2).frame(width: width, height: height))

            // Bubble 2
            Circle()
                .fill(Color("#FF6B9D").opacity(0.4))
                .frame(width: height * 0.2, height: height * 0.2)
                .offset(x: bubbleOffset2, y: -height * 0.05)
                .mask(
                    RoundedRectangle(cornerRadius: height / 2).frame(width: width, height: height))

            // Bubble 3
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: height * 0.15, height: height * 0.15)
                .offset(x: bubbleOffset3, y: height * 0.15)
                .mask(
                    RoundedRectangle(cornerRadius: height / 2).frame(width: width, height: height))
        }
    }

    private func startLiquidAnimations() {
        // Wave animation
        withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            waveOffset = 100
        }

        // Bubbles animation
        withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            bubbleOffset1 = 150
        }

        withAnimation(Animation.linear(duration: 4.5).repeatForever(autoreverses: false)) {
            bubbleOffset2 = 180
        }

        withAnimation(Animation.linear(duration: 3.8).repeatForever(autoreverses: false)) {
            bubbleOffset3 = 120
        }

        // Shimmer animation
        withAnimation(Animation.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            liquidShimmer = 1.0
        }
    }
}

// MARK: - Custom Liquid Wave Shape

struct LiquidWave: Shape {
    var progress: CGFloat
    var waveHeight: CGFloat
    var offset: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(progress, offset) }
        set {
            progress = newValue.first
            offset = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width * progress
        let height = rect.height

        if width <= 0 { return path }

        // Start from bottom left
        path.move(to: CGPoint(x: 0, y: height))

        // Bottom edge
        path.addLine(to: CGPoint(x: width, y: height))

        // Right edge with wave effect
        let wavePoints = stride(from: height, through: 0, by: -2.0).map { y in
            let relativeY = y / height
            let waveX = sin((relativeY * .pi * 4) + (offset * 0.02)) * waveHeight * (1 - relativeY)
            return CGPoint(x: width + waveX, y: y)
        }

        for point in wavePoints {
            path.addLine(to: point)
        }

        // Top wave
        let topY = waveHeight * sin(offset * 0.03)
        path.addLine(to: CGPoint(x: width, y: topY))

        // Close the path
        path.addLine(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: 0, y: height))

        return path
    }
}

// MARK: - Превью

#Preview("Vertical") {
    RosieLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    RosieLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
