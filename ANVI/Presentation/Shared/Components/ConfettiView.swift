import SwiftUI

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    let particleCount: Int
    let duration: Double

    init(particleCount: Int = 80, duration: Double = 2.5) {
        self.particleCount = particleCount
        self.duration = duration
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    ConfettiPieceView(particle: particle)
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { i in
            ConfettiParticle(
                id: i,
                x: CGFloat.random(in: 0...size.width),
                startY: -20,
                endY: size.height + 20,
                color: confettiColors.randomElement() ?? .yellow,
                size: CGFloat.random(in: 6...14),
                rotation: Double.random(in: 0...360),
                duration: Double.random(in: 1.5...duration),
                delay: Double.random(in: 0...0.8)
            )
        }
    }

    private let confettiColors: [Color] = [
        AppTheme.Colors.primary, AppTheme.Colors.secondary, AppTheme.Colors.accent,
        AppTheme.Colors.readModule, AppTheme.Colors.writeModule, AppTheme.Colors.drawModule,
        .pink, .mint, .orange
    ]
}

struct ConfettiParticle: Identifiable {
    let id: Int
    let x: CGFloat
    let startY: CGFloat
    let endY: CGFloat
    let color: Color
    let size: CGFloat
    let rotation: Double
    let duration: Double
    let delay: Double
}

struct ConfettiPieceView: View {
    let particle: ConfettiParticle
    @State private var yOffset: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(particle.color)
            .frame(width: particle.size, height: particle.size * 0.5)
            .rotationEffect(.degrees(rotation))
            .position(x: particle.x, y: yOffset)
            .opacity(opacity)
            .onAppear {
                yOffset = particle.startY
                withAnimation(
                    .easeIn(duration: particle.duration)
                    .delay(particle.delay)
                ) {
                    yOffset = particle.endY
                    rotation = particle.rotation + Double.random(in: 180...720)
                }
                withAnimation(
                    .easeIn(duration: 0.4)
                    .delay(particle.delay + particle.duration - 0.4)
                ) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Star burst
struct StarBurstView: View {
    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 1
    let color: Color

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                Image(systemName: AppIcons.star)
                    .font(.system(size: 24, weight: .black))
                    .foregroundColor(color)
                    .offset(x: scale * cos(Double(i) * .pi / 4) * 60,
                            y: scale * sin(Double(i) * .pi / 4) * 60)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) {
                opacity = 0
            }
        }
    }
}
