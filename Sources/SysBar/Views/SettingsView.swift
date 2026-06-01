import SwiftUI

struct SettingsView: View {
    @AppStorage("portDetection") private var portDetection: Bool = true
    @AppStorage("showCountInMenuBar") private var showCountInMenuBar: Bool = true
    @AppStorage("refreshInterval") private var refreshInterval: Double = 2.5

    @State private var whitelist: [String] = AppSettings.shared.whitelist
    @State private var newKeyword = ""
    @FocusState private var keywordFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("SysBar Settings")
                .font(.system(size: 16, weight: .semibold))

            // Detection toggles
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Port-based detection", isOn: $portDetection)
                Toggle("Show count in menu bar", isOn: $showCountInMenuBar)
            }

            // Refresh interval
            VStack(alignment: .leading, spacing: 6) {
                Text("Refresh Interval")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                Picker("", selection: $refreshInterval) {
                    Text("1s").tag(1.0)
                    Text("2s").tag(2.0)
                    Text("2.5s").tag(2.5)
                    Text("5s").tag(5.0)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Divider()

            // Whitelist editor
            VStack(alignment: .leading, spacing: 8) {
                Text("Whitelist Keywords (\(whitelist.count))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)

                // Add field ABOVE the list so it's always visible
                HStack {
                    TextField("Add keyword…", text: $newKeyword)
                        .textFieldStyle(.roundedBorder)
                        .focused($keywordFieldFocused)
                        .onSubmit(addKeyword)
                    Button("Add", action: addKeyword)
                        .disabled(newKeyword.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                // Scrollable list of existing keywords
                List {
                    ForEach(whitelist, id: \.self) { keyword in
                        HStack {
                            Text(keyword)
                                .font(.system(size: 12, design: .monospaced))
                            Spacer()
                            Button {
                                remove(keyword)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(minHeight: 180, maxHeight: .infinity)
                .border(Color.secondary.opacity(0.2))
            }

            Divider()

            HStack {
                Button("Reset to Defaults", action: resetDefaults)
                Spacer()
                Button("Quit SysBar") { NSApp.terminate(nil) }
                    .foregroundColor(.red)
            }
        }
        .padding(20)
        .frame(width: 420, height: 600)
        .onAppear {
            whitelist = AppSettings.shared.whitelist
            // Give the window a moment to become key, then focus the field
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                keywordFieldFocused = true
            }
        }
    }

    private func addKeyword() {
        let kw = newKeyword.trimmingCharacters(in: .whitespaces)
        guard !kw.isEmpty, !whitelist.contains(kw) else { return }
        whitelist.append(kw)
        AppSettings.shared.whitelist = whitelist
        newKeyword = ""
        keywordFieldFocused = true
    }

    private func remove(_ keyword: String) {
        whitelist.removeAll { $0 == keyword }
        AppSettings.shared.whitelist = whitelist
    }

    private func resetDefaults() {
        whitelist = AppSettings.defaultWhitelist
        AppSettings.shared.whitelist = whitelist
        portDetection = true
        refreshInterval = 2.5
        showCountInMenuBar = true
    }
}
