import SwiftUI

struct AnimatedBackground: View {
    var accent: Color = Color(hex: "00C6FF")
    @State private var animate = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0B1418"), Color(hex: "0F2027"), Color(hex: "1B2A33")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(accent.opacity(0.35))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: animate ? 130 : -130, y: animate ? -180 : -60)

            Circle()
                .fill(Color(hex: "7B2FF7").opacity(0.30))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: animate ? -110 : 120, y: animate ? 220 : 320)

            Circle()
                .fill(Color(hex: "F107A3").opacity(0.18))
                .frame(width: 220, height: 220)
                .blur(radius: 60)
                .offset(x: animate ? 60 : -60, y: animate ? 60 : 260)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}