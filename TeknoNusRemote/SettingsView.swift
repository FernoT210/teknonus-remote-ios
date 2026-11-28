import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PcStore

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Bağlantı Tercihleri")) {
                    Toggle("Otomatik Yeniden Bağlanma", isOn: Binding(
                        get: { store.settings.autoReconnect },
                        set: { store.saveSettings(AppSettings(darkTheme: store.settings.darkTheme, autoReconnect: $0, connectionQuality: store.settings.connectionQuality)) }
                    ))
                    Text("Kalite: \(store.settings.connectionQuality)")
                        .font(.subheadline)
                }

                Section(header: Text("Gizlilik ve Güvenlik")) {
                    Text(" Tüm erişim yalnızca Tailscale özel ağı (100.64.0.0/10) üzerinden gerçekleşir.\n Dış internete 3389 portu açılmaz.\n Parolalar iOS Keychain içerisinde donanım şifreli tutulur.")
                        .font(.caption)
                }

                Section {
                    Text("TeknoNus Remote iOS v1.0.0")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("Ayarlar")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }
}