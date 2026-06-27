//
//  SettingsView.swift
//  FinanceApp2.0
//
//  Created by Ria Angela Tanujaya on 21/06/26.
//


// SettingsView.swift
// Display preferences, security, iCloud sync toggle, and about info.

import SwiftUI

struct SettingsView: View {
    @AppStorage("iCloudSyncEnabled") private var iCloudSyncEnabled = false
    @AppStorage("faceIDLockEnabled") private var faceIDLockEnabled = false
    @AppStorage("appAppearance") private var appAppearance = "system" // "system", "light", "dark"

    @State private var showRestartAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Display") {
                    Picker("Appearance", selection: $appAppearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                }

                Section {
                    Toggle("iCloud Sync", isOn: $iCloudSyncEnabled)
                        .onChange(of: iCloudSyncEnabled) { _, _ in
                            showRestartAlert = true
                        }
                } header: {
                    Text("Data")
                } footer: {
                    Text("Syncs your transactions across devices signed into the same iCloud account. Requires restarting the app to take effect.")
                }

                Section {
                    Toggle("Require Face ID", isOn: $faceIDLockEnabled)
                } header: {
                    Text("Security")
                } footer: {
                    Text("Locks the app behind Face ID every time it's opened.")
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(appVersionString).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Restart required", isPresented: $showRestartAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Quit and reopen the app for the iCloud sync change to take effect.")
            }
        }
    }

    private var appVersionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView()
}