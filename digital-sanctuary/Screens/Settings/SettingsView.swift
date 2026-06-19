import SwiftUI
import LocalAuthentication
import UserNotifications

// MARK: - Settings View
struct SettingsView: View {
    @AppStorage("biometricEnabled")     private var biometricEnabled: Bool = false
    @AppStorage("incognitoMode")        private var incognitoMode: Bool = false
    @AppStorage("selectedTheme")        private var selectedThemeRaw: String = AppTheme.lightSanctuary.rawValue
    @AppStorage("morningReminderTime")  private var morningReminderTime: Date = defaultMorningTime()
    @AppStorage("eveningReminderTime")  private var eveningReminderTime: Date = defaultEveningTime()
    @AppStorage("morningReminderOn")    private var morningReminderOn: Bool = true
    @AppStorage("eveningReminderOn")    private var eveningReminderOn: Bool = true

    @State private var showMorningTimePicker = false
    @State private var showEveningTimePicker = false
    @State private var biometricError: String? = nil

    private var selectedTheme: AppTheme {
        AppTheme(rawValue: selectedThemeRaw) ?? .lightSanctuary
    }

    private let settingsQuote = "Setting the environment is as important as the practice itself. In quietude, we find our voice."

    var body: some View {
        ZStack {
            Color.dsBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                DSAppHeader()
                DSPrimaryDivider()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: DSSpacing.xl) {
                        pageHeader
                        securitySection
                        mindfulRemindersSection
                        visualAtmosphereSection
                        QuoteCard(quote: settingsQuote)
                    }
                    .padding(DSSpacing.md)
                    .padding(.bottom, DSSpacing.xxl)
                }
            }
        }
    }

    // MARK: - Page Header
    private var pageHeader: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text("Settings")
                .font(.dsH2)
                .foregroundColor(.dsTextPrimary)
            Text("Customize your sanctuary for a more mindful experience.")
                .font(.dsBodyM)
                .foregroundColor(.dsTextSecondary)
        }
    }

    // MARK: - Security & Privacy
    private var securitySection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(title: "Security & Privacy")

            DSCard {
                VStack(spacing: 0) {
                    SettingsToggleRow(
                        icon: "touchid",
                        title: "Biometric Lock",
                        subtitle: "Secure your journal with FaceID or TouchID",
                        isOn: $biometricEnabled
                    )
                    .onChange(of: biometricEnabled) { _, newValue in
                        if newValue { authenticateBiometric() }
                    }

                    DSSubtleDivider().padding(.vertical, DSSpacing.xs)

                    SettingsToggleRow(
                        icon: "eye.slash",
                        title: "Incognito Mode",
                        subtitle: "Hide entry previews in the timeline",
                        isOn: $incognitoMode
                    )
                }
            }
        }
    }

    // MARK: - Mindful Reminders
    private var mindfulRemindersSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(title: "Mindful Reminders")

            DSCard {
                VStack(spacing: 0) {
                    SettingsReminderRow(
                        icon: "sun.horizon",
                        title: "Morning Intention",
                        subtitle: "Set your focus for the day ahead",
                        time: $morningReminderTime,
                        isOn: $morningReminderOn,
                        showPicker: $showMorningTimePicker
                    )

                    if showMorningTimePicker {
                        DatePicker("", selection: $morningReminderTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .onChange(of: morningReminderTime) {
                                scheduleReminder(time: morningReminderTime, identifier: "morning", title: "Morning Intention", body: "Set your focus for the day ahead.")
                            }
                    }

                    DSSubtleDivider().padding(.vertical, DSSpacing.xs)

                    SettingsReminderRow(
                        icon: "moon.stars",
                        title: "Evening Gratitude",
                        subtitle: "Review and give thanks for your day",
                        time: $eveningReminderTime,
                        isOn: $eveningReminderOn,
                        showPicker: $showEveningTimePicker
                    )

                    if showEveningTimePicker {
                        DatePicker("", selection: $eveningReminderTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .onChange(of: eveningReminderTime) {
                                scheduleReminder(time: eveningReminderTime, identifier: "evening", title: "Evening Gratitude", body: "Review and give thanks for your day.")
                            }
                    }
                }
            }
        }
    }

    // MARK: - Visual Atmosphere
    private var visualAtmosphereSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(title: "Visual Atmosphere")

            VStack(spacing: DSSpacing.sm) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    ThemeSwatch(
                        theme: theme,
                        isActive: selectedTheme == theme,
                        onSelect: { selectedThemeRaw = theme.rawValue }
                    )
                }
            }
        }
    }

    // MARK: - Biometric Auth
    private func authenticateBiometric() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            biometricEnabled = false
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Enable biometric lock for Digital Sanctuary") { success, _ in
            DispatchQueue.main.async {
                if !success { biometricEnabled = false }
            }
        }
    }

    // MARK: - Notification Scheduling
    private func scheduleReminder(time: Date, identifier: String, title: String, body: String) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Digital Sanctuary"
            content.body = body
            content.sound = .default

            let components = Calendar.current.dateComponents([.hour, .minute], from: time)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: DSSpacing.md) {
            Circle()
                .fill(Color.dsTertiary)
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: DSIconSize.sm))
                        .foregroundColor(.dsPrimaryDark)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.dsLabelL)
                    .foregroundColor(.dsTextPrimary)
                Text(subtitle)
                    .font(.dsBodyS)
                    .foregroundColor(.dsTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .tint(.dsPrimaryDark)
                .labelsHidden()
        }
    }
}

// MARK: - Settings Reminder Row
struct SettingsReminderRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var time: Date
    @Binding var isOn: Bool
    @Binding var showPicker: Bool

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "hh:mm a"
        return f.string(from: time)
    }

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                showPicker.toggle()
            }
        } label: {
            HStack(spacing: DSSpacing.md) {
                Circle()
                    .fill(Color.dsSecondaryLight)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: DSIconSize.sm))
                            .foregroundColor(.dsSecondaryDark)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.dsLabelL)
                        .foregroundColor(.dsTextPrimary)
                    Text(subtitle)
                        .font(.dsBodyS)
                        .foregroundColor(.dsTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Text(timeString)
                    .font(.dsLabelM)
                    .foregroundColor(.dsTextSecondary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.dsTextTertiary)
                    .rotationEffect(showPicker ? .degrees(90) : .degrees(0))
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Theme Swatch
struct ThemeSwatch: View {
    let theme: AppTheme
    let isActive: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                ZStack(alignment: .leading) {
                    // Gradient background
                    LinearGradient(
                        colors: theme.gradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: DSRadius.md))
                    .overlay(
                        RoundedRectangle(cornerRadius: DSRadius.md)
                            .stroke(isActive ? Color.dsPrimaryDark : Color.clear, lineWidth: 2)
                    )

                    // Color swatches
                    HStack(spacing: -6) {
                        ForEach(theme.swatchColors.indices, id: \.self) { i in
                            Circle()
                                .fill(theme.swatchColors[i])
                                .frame(width: 20, height: 20)
                                .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                        }
                    }
                    .padding(.leading, DSSpacing.md)
                }

                HStack {
                    Text(theme.rawValue)
                        .font(.dsLabelM)
                        .foregroundColor(.dsTextPrimary)
                    if isActive {
                        Text("Currently Active")
                            .font(.dsCaption)
                            .foregroundColor(.dsTextSecondary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Default Times
private func defaultMorningTime() -> Date {
    Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
}

private func defaultEveningTime() -> Date {
    Calendar.current.date(from: DateComponents(hour: 21, minute: 30)) ?? Date()
}

// MARK: - AppStorage Date Support
extension Date: RawRepresentable {
    public var rawValue: String { timeIntervalSinceReferenceDate.description }
    public init?(rawValue: String) {
        guard let ti = TimeInterval(rawValue) else { return nil }
        self.init(timeIntervalSinceReferenceDate: ti)
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
}
