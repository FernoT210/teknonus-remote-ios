import SwiftUI

struct AddEditPcView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PcStore
    let existingPc: RemotePc?

    @State private var name: String = ""
    @State private var tailscaleIp: String = ""
    @State private var magicDns: String = ""
    @State private var portStr: String = "3389"
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var testResultText: String? = nil
    @State private var testSuccess: Bool = false
    @State private var isTesting: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Not: Yerleşik Windows RDP sunucusu yalnızca Windows Pro, Enterprise, Education ve Server sürümlerinde çalışır.")
                        .font(.caption)
                        .foregroundColor(.blue)
                }

                Section(header: Text("Bilgisayar Bilgileri")) {
                    TextField("Bilgisayar Adı (Örn: Ofis PC)", text: $name)
                    TextField("Tailscale IP Adresi (100.x.x.x)", text: $tailscaleIp)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                    TextField("Alternatif MagicDNS (Opsiyonel)", text: $magicDns)
                        .autocapitalization(.none)
                    TextField("RDP Portu (3389)", text: $portStr)
                        .keyboardType(.numberPad)
                }

                Section(header: Text("Windows Oturum Bilgileri")) {
                    TextField("Windows Kullanıcı Adı", text: $username)
                        .autocapitalization(.none)
                    SecureField(existingPc == nil ? "Windows Parolası" : "Yeni Parola (Opsiyonel)", text: $password)
                    Text("Parolanız iOS Keychain donanım kasasında şifrelenerek saklanır.")
                        .font(.caption2)
                        .foregroundColor(.green)
                }

                Section {
                    Button(action: runConnectionTest) {
                        HStack {
                            Image(systemName: "network")
                            Text(isTesting ? "Test Ediliyor..." : "Bağlantıyı Test Et")
                        }
                    }
                    if let res = testResultText {
                        Text(res)
                            .font(.caption.bold())
                            .foregroundColor(testSuccess ? .green : .red)
                    }
                }
            }
            .navigationTitle(existingPc == nil ? "Yeni Bilgisayar" : "Bilgisayarı Düzenle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        let host = tailscaleIp.trimmingCharacters(in: .whitespacesAndNewlines)
                        let dns = magicDns.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !name.isEmpty, (!host.isEmpty || !dns.isEmpty), !username.isEmpty else { return }
                        store.saveOrUpdatePc(
                            id: existingPc?.id,
                            name: name,
                            ip: tailscaleIp,
                            dns: magicDns,
                            port: Int(portStr) ?? 3389,
                            username: username,
                            password: password
                        )
                        dismiss()
                    }
                }
            }
            .onAppear {
                if let pc = existingPc {
                    name = pc.name
                    tailscaleIp = pc.tailscaleIp
                    magicDns = pc.magicDns
                    portStr = String(pc.port)
                    username = pc.username
                }
            }
        }
    }

    private func runConnectionTest() {
        let target = tailscaleIp.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? magicDns.trimmingCharacters(in: .whitespacesAndNewlines)
            : tailscaleIp.trimmingCharacters(in: .whitespacesAndNewlines)
        let port = Int(portStr) ?? 3389
        isTesting = true
        TailscaleNetworkMonitor.probeTcpPort(host: target, port: port) { ok, ms in
            isTesting = false
            testSuccess = ok
            testResultText = ok
                ? " Bağlantı Başarılı! Gecikme: \(ms) ms (RDP portu açık)"
                : " Bağlantı kurulamadı. Tailscale VPN'in ve Windows RDP'nin açık olduğunu doğrulayın."
        }
    }
}