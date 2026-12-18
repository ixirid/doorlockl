import SwiftUI

struct SuccessView: View {
    @ObservedObject var vm: DoorViewModel
    let message: String

    @State private var drawProgress: CGFloat = 0
    @State private var showText = false
    @State private var glow = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0B4D2C"), Color(hex: "15803D"), Color(hex: "22C55E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: "86EFAC").opacity(glow ? 0.35 : 0.15))
                .frame(width: 420, height: 420)
                .blur(radius: 80)

            VStack(spacing: 28) {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 190, height: 190)
                        .overlay(
                            Circle().stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.6), .white.opacity(0.05)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                        )
                        .shadow(color: Color(hex: "86EFAC").opacity(0.6), radius: 30)

                    CheckmarkShape()
                        .trim(from: 0, to: drawProgress)
                        .stroke(
                            LinearGradient(
                                colors: [.white, Color(hex: "BBF7D0")],
                                startPoint: .leading, endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 14, lineCap: .round, lineJoin: .round)
                        )
                        .frame(width: 110, height: 110)
                }
                .scaleEffect(showText ? 1 : 0.85)
                .opacity(showText ? 1 : 0)

                VStack(spacing: 10) {
                    Text("Дверь открыта")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Проходите!")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.92))
                    Text(message)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 6)
                        .padding(.horizontal, 40)
                        .multilineTextAlignment(.center)
                }
                .opacity(showText ? 1 : 0)
                .offset(y: showText ? 0 : 20)
            }
        }
        .onAppear {
            Haptics.success()
            withAnimation(.easeOut(duration: 0.6).delay(0.15)) {
                showText = true
            }
            withAnimation(.easeInOut(duration: 0.7).delay(0.35)) {
                drawProgress = 1.0
            }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                glow = true
            }
        }
    }
}

private struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w * 0.14, y: h * 0.55))
        p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.80))
        p.addLine(to: CGPoint(x: w * 0.86, y: h * 0.22))
        return p
    }
}