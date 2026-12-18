import SwiftUI

struct AdminUnlockView: View {
    @ObservedObject var vm: DoorViewModel
    @State private var entered: String = ""
    @State private var shake: CGFloat = 0

    private let maxDigits = 4

    var body: some View {
        ZStack {
            VStack(spacing: 22) {
                HStack {
                    Button {
                        Haptics.impact(.light)
                        withAnimation { vm.screen = .home }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                Spacer().frame(height: 10)

                ZStack {
                    Circle().fill(.ultraThinMaterial).frame(width: 86, height: 86)
                    Image(systemName: "lock.rotation")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, Color(hex: "FFB547")],
                            startPoint: .top, endPoint: .bottom
                        ))
                }

                Text("Админ-панель")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Введите код администратора")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))

                HStack(spacing: 18) {
                    ForEach(0..<maxDigits, id: \.self) { i in
                        Circle()
                            .fill(i < entered.count ? Color(hex: "FFB547") : Color.white.opacity(0.15))
                            .frame(width: 18, height: 18)
                            .scaleEffect(i < entered.count ? 1.15 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: entered.count)
                    }
                }
                .offset(x: shake)

                Spacer()

                VStack(spacing: 14) {
                    ForEach(0..<4) { row in
                        HStack(spacing: 18) {
                            ForEach(0..<3) { col in
                                let idx = row * 3 + col
                                if idx == 11 {
                                    Color.clear.frame(width: 78, height: 78)
                                } else if idx == 9 {
                                    deleteKey
                                } else if idx == 10 {
                                    digitKey("0")
                                } else {
                                    digitKey("\(idx + 1)")
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
    }

    private var deleteKey: some View {
        Button {
            guard !entered.isEmpty else { return }
            Haptics.impact(.light)
            entered.removeLast()
        } label: {
            Image(systemName: "delete.left.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: 78, height: 78)
                .background(Circle().fill(.ultraThinMaterial))
        }
        .buttonStyle(.plain)
    }

    private func digitKey(_ digit: String) -> some View {
        Button {
            Haptics.impact(.light)
            guard entered.count < maxDigits else { return }
            entered.append(digit)
            if entered.count == maxDigits { attempt() }
        } label: {
            Text(digit)
                .font(.system(size: 30, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 78, height: 78)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
    }

    private func attempt() {
        let code = entered
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            if vm.verifyAdmin(code) {
                Haptics.success()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                    vm.screen = .admin
                }
            } else {
                Haptics.error()
                vm.showToast("Неверный админ-код")
                withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) { shake = -10 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) { shake = 10 }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { shake = 0 }
                }
                entered = ""
            }
        }
    }
}