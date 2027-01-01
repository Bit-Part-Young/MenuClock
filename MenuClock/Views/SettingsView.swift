import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsManager
    @EnvironmentObject var ticker: ClockTicker
    @StateObject private var launchAtLogin = LaunchAtLoginManager.shared
    @StateObject private var updates = UpdateManager.shared
    @ViewState private var showingAdd = false

    private var language: AppLanguage { settings.language }

    var body: some View {
        VStack(spacing: 0) {
            preview
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    displaySection
                    clocksSection
                    generalSection
                }
                .padding(20)
            }
        }
        .frame(width: 536, height: 620)
        .onAppear { launchAtLogin.refreshStatus() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin.refreshStatus()
        }
        .navigationTitle(language.text("MenuClock Settings", "MenuClock 设置"))
        .sheet(isPresented: $showingAdd) {
            TimeZonePickerView { city in
                settings.add(WorldClock(timeZoneIdentifier: city.timeZoneIdentifier, label: city.name))
            }
        }
    }

    private var preview: some View {
        HStack(spacing: 10) {
            Image(systemName: "menubar.rectangle")
                .foregroundStyle(.tint)
            Text(language.text("Preview", "预览"))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(MenuBarViewModel.compute(now: ticker.now, settings: settings))
                .font(.system(size: 14, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 7))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private func row<Control: View>(_ title: String, controlWidth: CGFloat? = nil, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 12) {
            Text(title)
            Spacer(minLength: 0)
            control()
                .labelsHidden()
                .accessibilityLabel(title)
                .frame(width: controlWidth, alignment: .trailing)
        }
        .frame(minHeight: 26)
    }

    private func options<Option: CaseIterable & Hashable>(
        _ title: String, _ selection: Binding<Option>, name: (Option) -> String
    ) -> some View {
        let values = Array(Option.allCases)
        return row(title, controlWidth: 250) {
            SettingsPopUp(titles: values.map(name), selected: values.firstIndex(of: selection.wrappedValue)) {
                selection.wrappedValue = values[$0]
            }
        }
    }

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(language.text("Menu Bar Display", "菜单栏显示")).font(.headline)
            GroupBox {
                VStack(spacing: 6) {
                    Picker(language.text("Clocks", "时钟"), selection: $settings.menuBarMode) {
                        ForEach(MenuBarMode.allCases) { mode in
                            Text(mode.displayName(in: language)).tag(mode)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .padding(.bottom, 4)

                    if settings.menuBarMode != .primaryOnly {
                        if settings.worldClocks.isEmpty {
                            Button(language.text("Add a City for the Secondary Clock", "为第二时钟添加城市")) {
                                showingAdd = true
                            }
                            .buttonStyle(.link)
                        } else {
                            row(language.text("Secondary Clock", "第二时钟"), controlWidth: 250) {
                                let clocks = settings.worldClocks
                                SettingsPopUp(titles: clocks.map(\.displayName),
                                              selected: clocks.firstIndex { $0.id == settings.secondaryClockID }) {
                                    settings.secondaryClockID = clocks[$0].id
                                }
                            }
                        }
                    }

                    if settings.menuBarMode == .primaryPlusSecondary && !settings.worldClocks.isEmpty {
                        row(language.text("Time and Date Reference", "时间与日期基准"), controlWidth: 250) {
                            SettingsPopUp(
                                titles: [language.text("Local Time", "本地时间"),
                                         language.text("Secondary Clock", "第二时钟")],
                                selected: settings.useSecondaryReference ? 1 : 0
                            ) { settings.useSecondaryReference = $0 == 1 }
                        }
                        options(language.text("Clock Order", "时钟顺序"), $settings.menuBarClockOrder) {
                            $0.displayName(in: language)
                        }
                        options(language.text("Separator", "分隔符"), $settings.menuBarSeparator) {
                            $0.displayName(in: language)
                        }
                        row(language.text("Local Time Zone Label", "显示本地时区标签")) {
                            Toggle("", isOn: $settings.showPrimaryLabel).toggleStyle(.switch).controlSize(.small)
                        }
                    }

                    Divider().padding(.vertical, 2)
                    options(language.text("Time Format", "时间格式"), $settings.timeFormat) {
                        $0.displayName(in: language)
                    }
                    options(language.text("Date Format", "日期格式"), $settings.menuBarDateStyle) {
                        $0.displayName(in: language)
                    }
                    if settings.menuBarDateStyle != .hidden {
                        options(language.text("Date Position", "日期位置"), $settings.menuBarDatePosition) {
                            $0.displayName(in: language)
                        }
                    }
                }
                .padding(8)
            }
        }
    }

    private var clocksSection: some View {
        VStack(spacing: 7) {
            HStack {
                Text(language.text("World Clocks", "世界时钟")).font(.headline)
                Spacer()
                Button { showingAdd = true } label: {
                    Label(language.text("Add City", "添加城市"), systemImage: "plus")
                }
                .controlSize(.small)
            }
            GroupBox {
                if settings.worldClocks.isEmpty {
                    Text(language.text("Add a city to see its time in the dropdown.", "添加城市后，可在下拉面板中查看当地时间。"))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 48)
                } else {
                    List {
                        ForEach(settings.worldClocks) { clock in
                            clockRow(clock)
                        }
                        .onMove { settings.move(from: $0, to: $1) }
                        .onDelete { settings.remove(at: $0) }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .frame(height: CGFloat(min(settings.worldClocks.count, 3)) * 48)
                }
            }
        }
    }

    private func clockRow(_ clock: WorldClock) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                TextField(WorldClock.prettify(identifier: clock.timeZoneIdentifier), text: Binding(
                    get: { clock.label },
                    set: { settings.updateLabel(id: clock.id, label: $0) }
                ))
                .textFieldStyle(.plain)
                .fontWeight(.medium)
                .help(language.text("Edit city label", "编辑城市标签"))
                Text(clock.timeZoneIdentifier).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(TimeFormatting.timeString(for: ticker.now, in: clock.timeZone))
                .monospacedDigit()
                .fixedSize()
            Button {
                settings.worldClocks.removeAll { $0.id == clock.id }
            } label: {
                Label(language.text("Remove City", "移除城市"), systemImage: "minus.circle")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.borderless)
        }
        .frame(height: 40)
    }

    private var updateSection: some View {
        VStack(alignment: .leading, spacing: 5) {
            row(language.text("Automatically Check for Updates", "自动检查更新")) {
                Toggle("", isOn: $updates.automatic).toggleStyle(.switch).controlSize(.small)
            }
            if updates.automatic {
                options(language.text("Check Frequency", "检查频率"), $updates.frequency) {
                    $0.displayName(in: language)
                }
            }
            HStack {
                Text("MenuClock \(UpdateChecker.installed)")
                Spacer()
                if case .checking = updates.status {
                    ProgressView().controlSize(.small)
                    Text(language.text("Checking…", "正在检查…"))
                } else {
                    Button(language.text("Check for Updates…", "检查更新…")) {
                        updates.checkNow()
                    }
                }
            }
            switch updates.status {
            case .idle, .checking:
                EmptyView()
            case .current:
                Text(language.text("MenuClock is up to date.", "已是最新版本。"))
            case .available(let version):
                Link(language.text("View version \(version) on GitHub", "在 GitHub 查看 \(version) 版"),
                     destination: UpdateChecker.releases)
            case .failed:
                Link(language.text("Check failed. View releases on GitHub.", "检查失败，前往 GitHub 查看发布版本。"),
                     destination: UpdateChecker.releases)
            }
        }
    }

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(language.text("General", "通用")).font(.headline)
            GroupBox {
                VStack(spacing: 6) {
                    options(language.text("Language", "语言"), $settings.language) {
                        $0.displayName(in: language)
                    }
                    options(language.text("Appearance", "外观"), $settings.appearance) {
                        $0.displayName(in: language)
                    }
                    row(language.text("Launch at Login", "登录时启动")) {
                        Toggle("", isOn: Binding(
                            get: { launchAtLogin.isEnabled },
                            set: { launchAtLogin.setEnabled($0) }
                        ))
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    }
                    if launchAtLogin.needsApproval || launchAtLogin.registrationFailed {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(launchAtLogin.needsApproval
                                 ? language.text("Allow MenuClock in System Settings to finish setup.",
                                                 "请在系统设置中允许 MenuClock 登录时启动。")
                                 : language.text("macOS could not change the login item. Add or remove MenuClock.app under Open at Login in System Settings.",
                                                 "macOS 未能更改登录项。请在系统设置的“登录时打开”列表中添加或移除 MenuClock.app。"))
                                .fixedSize(horizontal: false, vertical: true)
                            Button(language.text("Open Login Items…", "打开登录项设置…")) {
                                launchAtLogin.openLoginItems()
                            }
                            .buttonStyle(.link)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .font(.callout)
                    }
                    Divider()
                    updateSection
                }
                .padding(8)
            }
        }
    }
}

// Keep both edges aligned even when the selected city or language changes.
private struct SettingsPopUp: NSViewRepresentable {
    let titles: [String]
    let selected: Int?
    let select: (Int) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(select) }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: false)
        button.target = context.coordinator
        button.action = #selector(Coordinator.changed(_:))
        button.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return button
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSPopUpButton, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 250, height: nsView.intrinsicContentSize.height)
    }

    func updateNSView(_ button: NSPopUpButton, context: Context) {
        context.coordinator.select = select
        if button.itemTitles != titles {
            button.removeAllItems()
            // Insert directly into the menu to preserve cities with identical labels.
            for title in titles {
                button.menu?.addItem(withTitle: title, action: nil, keyEquivalent: "")
            }
        }
        button.selectItem(at: selected ?? -1)
    }

    final class Coordinator: NSObject {
        var select: (Int) -> Void
        init(_ select: @escaping (Int) -> Void) { self.select = select }

        @objc func changed(_ sender: NSPopUpButton) {
            if sender.indexOfSelectedItem >= 0 { select(sender.indexOfSelectedItem) }
        }
    }
}
