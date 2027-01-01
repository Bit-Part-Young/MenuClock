import SwiftUI

struct LanguagePicker: View {
    @EnvironmentObject var settings: SettingsManager

    var body: some View {
        Picker(settings.language.text("Language", "语言"), selection: $settings.language) {
            ForEach(AppLanguage.allCases, id: \.self) { option in
                Text(option.displayName(in: settings.language)).tag(option)
            }
        }
        .pickerStyle(.segmented)
        .fixedSize()
    }
}

struct OnboardingView: View {
    @EnvironmentObject var settings: SettingsManager
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock")
                .font(.system(size: 52))
                .foregroundStyle(.tint)
            Text(settings.language.text("Welcome to MenuClock", "欢迎使用 MenuClock"))
                .font(.title2.bold())
            LanguagePicker()
            Text(settings.language.text(
                "Click the time in the menu bar and open Settings to add cities and choose which clocks to show.",
                "点击菜单栏时间，打开“设置”即可添加城市并选择要显示的时钟。"
            ))
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
            Button(settings.language.text("Get Started", "开始使用")) {
                settings.hasCompletedOnboarding = true
                onComplete()
            }
            .keyboardShortcut(.defaultAction)
            .buttonStyle(.borderedProminent)
        }
        .padding(36)
        .frame(width: 480, height: 360)
    }
}
