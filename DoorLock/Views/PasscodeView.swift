import SwiftUI

struct PasscodeView: View {
    @ObservedObject var vm: DoorViewModel
    @State private var entered: String = ""
    @State private var shake: CGFloat = 0

    private let maxDigits = 4

    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                HStack {
                    Button {
                        Haptics.impact(.light)
                        withAnimation { vm.screen = .home }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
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
                    Circle().fill(.ultraThinMaterial).frame(width: 90, height: 90)
                    Image(systemName: "key.fill")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, Color(hex: "7B2FF7")],
                            startPoint: .top, endPoint: .bottom
                        ))
                }

                Text("Введите пароль")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Код из 4 цифр")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))

                HStack(spacing: 18) {
                    ForEach(0..<maxDigits, id: \.self) { i in
                        Circle()
                            .fill(i < entered.count ? Color(hex: "7B2FF7") : Color.white.opacity(0.15))
                            .frame(width: 18, height: 18)
                            .overlay(
                                Circle().stroke(
                                    Color(hex: "7B2FF7").opacity(i < entered.count ? 0.6 : 0),
                                    lineWidth: 4
                                )
                                .blur(radius: 4)
                            )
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
                                    emptyKey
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

    private var emptyKey: some View {
        Color.clear.frame(width: 78, height: 78)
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
            if entered.count == maxDigits {
                attempt()
            }
        } label: {
            Text(digit)
                .font(.system(size: 30, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 78, height: 78)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
                        .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
                )
        }
        .buttonStyle(.plain)
    }

    private func attempt() {
        let code = entered
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            let result = AuthService.shared.verify(passcode: code)
            switch result {
            case .success(let msg):
                Haptics.success()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    vm.screen = .success(msg)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + vm.openDuration) {
                    vm.reset()
                }
            case .failure(let err):
                Haptics.error()
                vm.showToast(err)
                withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                    shake = -10
                }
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