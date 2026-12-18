import SwiftUI

struct ContentView: View {
    @StateObject private var vm = DoorViewModel()

    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()

            switch vm.screen {
            case .home:
                HomeView(vm: vm)
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            case .passcode:
                PasscodeView(vm: vm)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .nfc:
                NFCView(vm: vm)
                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
            case .success(let message):
                SuccessView(vm: vm, message: message)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            case .adminUnlock:
                AdminUnlockView(vm: vm)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .admin:
                AdminView(vm: vm)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }

            if let toast = vm.toast {
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.yellow)
                        Text(toast)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(.ultraThinMaterial))
                    .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .shadow(color: .black.opacity(0.4), radius: 10, y: 4)
                    .padding(.bottom, 40)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(10)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: vm.screen)
    }
}