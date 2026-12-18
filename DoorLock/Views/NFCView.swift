import SwiftUI

struct NFCView: View {
    @ObservedObject var vm: DoorViewModel
    @State private var wavePhase: CGFloat = 0
    @State private var scanning = false
    @State private var scanProgress: CGFloat = 0

    private var cards: [NFCCard] { Storage.shared.cards }

    var body: some View {
        ZStack {
            VStack(spacing: 18) {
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
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(Color(hex: "F107A3").opacity(0.6), lineWidth: 2)
                            .frame(width: 90 + CGFloat(i) * 55, height: 90 + CGFloat(i) * 55)
                            .scaleEffect(1 + 0.2 * sin(wavePhase + Double(i) * 0.6))
                            .opacity(0.9 - Double(i) * 0.3)
                    }
                    ZStack {
                        Circle().fill(.ultraThinMaterial).frame(width: 90, height: 90)
                        Image(systemName: "wave.3.right")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(LinearGradient(
                                colors: [.white, Color(hex: "F107A3")],
                                startPoint: .top, endPoint: .bottom
                            ))
                    }
                }
                .frame(height: 200)

                Text("Приложите карту")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(cards.isEmpty ? "Карты не добавлены. Зайдите в админ-панель" : "Выберите карту для имитации считывания")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                Spacer()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(cards) { card in
                            CardRow(card: card) {
                                scan(card: card)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .frame(maxHeight: 220)
                .padding(.bottom, 20)
            }

            if scanning {
                ZStack {
                    Color.black.opacity(0.4).ignoresSafeArea()
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .trim(from: 0, to: scanProgress)
                                .stroke(Color(hex: "F107A3"), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                .frame(width: 70, height: 70)
                                .rotationEffect(.degrees(-90))
                            Image(systemName: "wave.3.right")
                                .font(.system(size: 26))
                                .foregroundColor(.white)
                        }
                        Text("Считывание…")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(30)
                    .background(RoundedRectangle(cornerRadius: 24).fill(.ultraThinMaterial))
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
                wavePhase = .pi * 2
            }
        }
    }

    private func scan(card: NFCCard) {
        guard !scanning else { return }
        Haptics.impact(.medium)
        withAnimation { scanning = true }
        scanProgress = 0
        withAnimation(.easeInOut(duration: 0.7)) { scanProgress = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            withAnimation { scanning = false }
            let result = AuthService.shared.verify(card: card)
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
            }
        }
    }
}

private struct CardRow: View {
    let card: NFCCard
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LinearGradient(
                            colors: [Color(hex: "F107A3"), Color(hex: "7B2FF7")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 46, height: 46)
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(card.title)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    Text(card.isExhausted ? "Лимит исчерпан" :
                         "Осталось: \(card.remainingUses) / \(card.maxUses)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(card.isExhausted ? .red.opacity(0.8) : .white.opacity(0.55))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white.opacity(0.35))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.1), lineWidth: 1))
            )
            .opacity(card.isExhausted ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .disabled(card.isExhausted)
    }
}