import SwiftUI

struct HomeView: View {
    @ObservedObject var vm: DoorViewModel
    @State private var pulse = false
    @State private var appeared = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 180, height: 180)
                        .overlay(
                            Circle().stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.4), .white.opacity(0.05)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                        )
                        .shadow(color: Color(hex: "00C6FF").opacity(0.4), radius: pulse ? 34 : 16)

                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 78, weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(hex: "00C6FF")],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .scaleEffect(pulse ? 1.06 : 1.0)
                }
                .scaleEffect(appeared ? 1 : 0.5)
                .opacity(appeared ? 1 : 0)
                .padding(.bottom, 28)

                Text("DoorLock")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Выберите способ разблокировки")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.top, 6)

                Spacer()

                VStack(spacing: 14) {
                    AuthButton(icon: "faceid", title: "Отпечаток пальца",
                               subtitle: "Touch ID", color: Color(hex: "00C6FF")) {
                        vm.authenticateBiometric()
                    }
                    AuthButton(icon: "key.fill", title: "Пароль",
                               subtitle: "Введите код доступа", color: Color(hex: "7B2FF7")) {
                        withAnimation { vm.screen = .passcode }
                    }
                    AuthButton(icon: "wave.3.right", title: "NFC карта",
                               subtitle: "Приложите карту к считывателю", color: Color(hex: "F107A3")) {
                        withAnimation { vm.screen = .nfc }
                    }
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 40)

                Button {
                    Haptics.impact(.light)
                    withAnimation { vm.screen = .adminUnlock }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "gearshape.fill")
                        Text("Админ")
                    }
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.65))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(.ultraThinMaterial))
                    .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                }
                .padding(.top, 22)
                .padding(.bottom, 28)
                .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.75, dampingFraction: 0.72).delay(0.05)) {
                appeared = true
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}