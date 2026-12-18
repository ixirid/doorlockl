import SwiftUI

struct AdminView: View {
    @ObservedObject var vm: DoorViewModel
    @State private var passcodes: [Passcode] = []
    @State private var cards: [NFCCard] = []
    @State private var settings: AppSettings = AppSettings()

    @State private var showAddPasscode = false
    @State private var showAddCard = false
    @State private var newPasscodeTitle = ""
    @State private var newPasscodeValue = ""
    @State private var newPasscodeLimit = "10"
    @State private var newCardTitle = ""
    @State private var newCardUID = ""
    @State private var newCardLimit = "10"

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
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
                    Text("Админ-панель")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(spacing: 18) {
                        settingsSection
                        passcodesSection
                        cardsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }

            if showAddPasscode {
                AddSheet(
                    title: "Новый пароль",
                    fields: [
                        ("Название", $newPasscodeTitle, "Например: Гость"),
                        ("Код (4 цифры)", $newPasscodeValue, "0000"),
                        ("Лимит использований", $newPasscodeLimit, "10"),
                    ],
                    onCancel: { withAnimation { showAddPasscode = false } },
                    onSave: addPasscode
                )
                .transition(.opacity)
            }

            if showAddCard {
                AddSheet(
                    title: "Новая NFC-карта",
                    fields: [
                        ("Название", $newCardTitle, "Например: Синяя карта"),
                        ("UID карты", $newCardUID, "A1B2C3D4"),
                        ("Лимит использований", $newCardLimit, "10"),
                    ],
                    onCancel: { withAnimation { showAddCard = false } },
                    onSave: addCard
                )
                .transition(.opacity)
            }
        }
        .onAppear { reload() }
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Настройки двери")

            VStack(spacing: 14) {
                HStack {
                    Image(systemName: "timer")
                        .foregroundColor(Color(hex: "00C6FF"))
                        .frame(width: 28)
                    Text("Время открытия")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Text(String(format: "%.1f сек", settings.doorOpenDuration))
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "00C6FF"))
                }

                Slider(value: Binding(
                    get: { settings.doorOpenDuration },
                    set: { newValue in
                        settings.doorOpenDuration = newValue
                        Storage.shared.settings = settings
                    }
                ), in: 1...15, step: 0.5)
                .tint(Color(hex: "00C6FF"))

                Divider().background(Color.white.opacity(0.1))

                Toggle(isOn: Binding(
                    get: { settings.hapticEnabled },
                    set: { newValue in
                        settings.hapticEnabled = newValue
                        Storage.shared.settings = settings
                    }
                )) {
                    HStack(spacing: 10) {
                        Image(systemName: "iphone.radiowaves.left.and.right")
                            .foregroundColor(Color(hex: "7B2FF7"))
                            .frame(width: 28)
                        Text("Виброотклик")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                .tint(Color(hex: "7B2FF7"))
            }
            .padding(16)
            .background(cardBackground)
        }
    }

    private var passcodesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("Пароли")
                Spacer()
                Button {
                    Haptics.impact(.light)
                    resetPasscodeForm()
                    withAnimation { showAddPasscode = true }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color(hex: "7B2FF7")))
                }
            }

            if passcodes.isEmpty {
                emptyState("Нет добавленных паролей")
            } else {
                VStack(spacing: 10) {
                    ForEach(passcodes) { p in
                        itemRow(
                            icon: "key.fill",
                            color: Color(hex: "7B2FF7"),
                            title: p.title,
                            subtitle: "Осталось: \(p.remainingUses) / \(p.maxUses)",
                            exhausted: p.isExhausted
                        ) {
                            deletePasscode(p)
                        }
                    }
                }
            }
        }
    }

    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("NFC-карты")
                Spacer()
                Button {
                    Haptics.impact(.light)
                    resetCardForm()
                    withAnimation { showAddCard = true }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color(hex: "F107A3")))
                }
            }

            if cards.isEmpty {
                emptyState("Нет добавленных карт")
            } else {
                VStack(spacing: 10) {
                    ForEach(cards) { c in
                        itemRow(
                            icon: "creditcard.fill",
                            color: Color(hex: "F107A3"),
                            title: c.title,
                            subtitle: "UID: \(c.uid) • Осталось: \(c.remainingUses) / \(c.maxUses)",
                            exhausted: c.isExhausted
                        ) {
                            deleteCard(c)
                        }
                    }
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(.white.opacity(0.55))
            .textCase(.uppercase)
            .tracking(1.2)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }

    private func emptyState(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundColor(.white.opacity(0.4))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(cardBackground)
    }

    private func itemRow(icon: String, color: Color, title: String, subtitle: String, exhausted: Bool, delete: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.22)).frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(exhausted ? .red.opacity(0.8) : .white.opacity(0.55))
            }

            Spacer()

            Button {
                Haptics.impact(.light)
                delete()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.red.opacity(0.85))
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.red.opacity(0.15)))
            }
        }
        .padding(12)
        .background(cardBackground)
        .opacity(exhausted ? 0.7 : 1)
    }

    private func reload() {
        passcodes = Storage.shared.passcodes
        cards = Storage.shared.cards
        settings = Storage.shared.settings
    }

    private func resetPasscodeForm() {
        newPasscodeTitle = ""
        newPasscodeValue = ""
        newPasscodeLimit = "10"
    }

    private func resetCardForm() {
        newCardTitle = ""
        newCardUID = ""
        newCardLimit = "10"
    }

    private func addPasscode() {
        let title = newPasscodeTitle.trimmingCharacters(in: .whitespaces)
        let value = newPasscodeValue.trimmingCharacters(in: .whitespaces)
        let limit = Int(newPasscodeLimit) ?? 0

        guard !title.isEmpty, value.count == 4, value.allSatisfy({ $0.isNumber }), limit > 0 else {
            vm.showToast("Проверьте поля: 4 цифры и лимит > 0")
            return
        }

        var all = Storage.shared.passcodes
        all.append(Passcode(title: title, hash: Crypto.sha256(value), maxUses: limit, usesCount: 0))
        Storage.shared.passcodes = all
        reload()
        withAnimation { showAddPasscode = false }
        Haptics.success()
        vm.showToast("Пароль добавлен")
    }

    private func addCard() {
        let title = newCardTitle.trimmingCharacters(in: .whitespaces)
        let uid = newCardUID.trimmingCharacters(in: .whitespaces).uppercased()
        let limit = Int(newCardLimit) ?? 0

        guard !title.isEmpty, !uid.isEmpty, limit > 0 else {
            vm.showToast("Проверьте поля")
            return
        }

        var all = Storage.shared.cards
        all.append(NFCCard(title: title, uid: uid, maxUses: limit, usesCount: 0))
        Storage.shared.cards = all
        reload()
        withAnimation { showAddCard = false }
        Haptics.success()
        vm.showToast("Карта добавлена")
    }

    private func deletePasscode(_ p: Passcode) {
        var all = Storage.shared.passcodes
        all.removeAll { $0.id == p.id }
        Storage.shared.passcodes = all
        reload()
    }

    private func deleteCard(_ c: NFCCard) {
        var all = Storage.shared.cards
        all.removeAll { $0.id == c.id }
        Storage.shared.cards = all
        reload()
    }
}

private struct AddSheet: View {
    let title: String
    let fields: [(String, Binding<String>, String)]
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture { onCancel() }

            VStack(spacing: 16) {
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 4)

                VStack(spacing: 12) {
                    ForEach(Array(fields.enumerated()), id: \.offset) { _, field in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(field.0)
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.55))
                            TextField(field.2, text: field.1)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.08))
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 1))
                                )
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                        }
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        Haptics.impact(.light)
                        onCancel()
                    } label: {
                        Text("Отмена")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.75))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.impact(.medium)
                        onSave()
                    } label: {
                        Text("Сохранить")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(LinearGradient(
                                        colors: [Color(hex: "7B2FF7"), Color(hex: "F107A3")],
                                        startPoint: .leading, endPoint: .trailing
                                    ))
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)
        }
    }
}