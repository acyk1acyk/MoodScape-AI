import SwiftUI

struct SettingsButton: View {
    @State private var showingSettings = false
    
    var body: some View {
        Button(action: {
            showingSettings = true
        }) {
            Image(systemName: "gearshape.fill")
                .font(.title2)
                .foregroundColor(.gray)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsSheet()
        }
    }
}

struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appSettings: AppSettings
    @State private var showingLocationSettings = false
    @State private var showingPrivacySettings = false

    @State private var showingRateAlert = false
    
    var body: some View {
        NavigationView {
            List {
                Section("Appearance") {
                    HStack {
                        Image(systemName: appSettings.isDarkMode ? "moon.fill" : "sun.max.fill")
                            .foregroundColor(.teal)
                        Text("Dark Mode")
                        Spacer()
                        Toggle("", isOn: $appSettings.isDarkMode)
                            .labelsHidden()
                    }
                }
                
                Section("Privacy") {
                    Button(action: {
                        showingLocationSettings = true
                    }) {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.teal)
                            Text("Location Services")
                                .foregroundColor(.primary)
                            Spacer()
                            Text("Enabled")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Button(action: {
                        showingPrivacySettings = true
                    }) {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.teal)
                            Text("Data Privacy")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                    }
                }
                
                Section("Support") {
                    HStack {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.teal)
                        Text("Help & FAQ")
                        Spacer()
                        Text("Available in Profile")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundColor(.teal)
                        Text("Contact Support")
                        Spacer()
                        Text("Available in Profile")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Section("About") {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.teal)
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Button(action: {
                        showingRateAlert = true
                    }) {
                        HStack {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                            Text("Rate MoodScape")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingLocationSettings) {
            LocationSettingsSheet()
        }
        .sheet(isPresented: $showingPrivacySettings) {
            PrivacySettingsSheet()
        }

        .alert("Rate MoodScape", isPresented: $showingRateAlert) {
            Button("Rate Now") {
                openAppStoreRating()
            }
            Button("Maybe Later", role: .cancel) { }
        } message: {
            Text("Enjoying MoodScape? Please take a moment to rate us on the App Store!")
        }
    }
    
    private func openAppStoreRating() {
        if let url = URL(string: "https://apps.apple.com/app/id123456789?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    SettingsButton()
        .environmentObject(AppSettings.shared)
}
// MARK: - Location Settings Sheet
struct LocationSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var locationEnabled = true
    @State private var preciseLocation = true
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location Services")
                            .font(.headline)
                        Text("MoodScape uses your location to provide personalized place recommendations based on your mood.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Permissions") {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.teal)
                        Text("Enable Location Services")
                        Spacer()
                        Toggle("", isOn: $locationEnabled)
                            .labelsHidden()
                    }
                    
                    HStack {
                        Image(systemName: "location.north.line.fill")
                            .foregroundColor(.teal)
                        Text("Precise Location")
                        Spacer()
                        Toggle("", isOn: $preciseLocation)
                            .labelsHidden()
                            .disabled(!locationEnabled)
                    }
                }
                
                Section("Privacy") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your location data is only used to find nearby places and is never stored or shared with third parties.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Section {
                    Button("Open System Settings") {
                        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settingsUrl)
                        }
                    }
                    .foregroundColor(.teal)
                }
            }
            .navigationTitle("Location Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

