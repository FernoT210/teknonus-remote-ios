import SwiftUI
import UIKit

struct HomeView: View {
    @ObservedObject var store: PcStore
    @State private var showAddSheet = false
    @State private var editingPc: RemotePc? = nil
    @State private var showSettings = false
    @State private var alertMessage: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                TeknoNusColors.navyDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Tailscale VPN Durum Karti
                        HStack(spacing: 12) {
                            Image(systemName: store.tailscaleStatus.isVpnActive ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                                .font(.title2)
                                .foregroundColor(store.tailscaleStatus.isVpnActive ? TeknoNusColors.statusGreen : TeknoNusColors.statusRed)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(store.tailscaleStatus.isVpnActive ? "Tailscale VPN Bağlı" : "Tailscale VPN Devre Dışı")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(store.tailscaleStatus.statusMessage)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(store.tailscaleStatus.isVpnActive ? Color.green.opacity(0.18) : Color.red.opacity(0.18))
                        )

                        Text("Bilgisayarlarım (\(store.pcs.count))")
                            .font(.headline)
                            .foregroundColor(TeknoNusColors.electricBlue)

                        if store.pcs.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "desktopcomputer")
                                    .font(.system(size: 40))
                                    .foregroundColor(TeknoNusColors.electricBlue)
                                Text("Henüz kayıtlı bilgisayar yok")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                Text("Sağ üstteki '+' butonuna dokunarak Windows PC'nizi ekleyin.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(RoundedRectangle(cornerRadius: 16).fill(TeknoNusColors.navyCardSurface))
                        } else {
                            ForEach(store.pcs) { pc in
                                pcCard(for: pc)
                            }
                        }
                    }
                    .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 10) {
                        TeknoNusLogo(size: 34)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("TeknoNus Remote")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("iOS Tailscale RDP İstemcisi")
                                .font(.caption2)
                                .foregroundColor(TeknoNusColors.electricBlue)
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button(action: { store.refreshAll() }) {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(TeknoNusColors.electricBlue)
                        }
                        Button(action: { showAddSheet = true }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(TeknoNusColors.electricBlue)
                        }
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEditPcView(store: store, existingPc: nil)
            }
            .sheet(item: $editingPc) { pc in
                AddEditPcView(store: store, existingPc: pc)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(store: store)
            }
            .alert("Bağlantı Bilgisi", isPresented: Binding(
                get: { alertMessage != nil },
                set: { if !$0 { alertMessage = nil } }
            )) {
                Button("App Store'da Aç") {
                    if let appStoreUrl = URL(string: "https://apps.apple.com/app/windows-app-mobile/id714464092") {
                        UIApplication.shared.open(appStoreUrl)
                    }
                }
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    @ViewBuilder
    private func pcCard(for pc: RemotePc) -> some View {
        let status = store.statuses[pc.id] ?? .checking
        let statusColor: Color = {
            switch status {
            case .online: return TeknoNusColors.statusGreen
            case .offline: return TeknoNusColors.statusRed
            case .checking: return TeknoNusColors.statusYellow
            }
        }()
        let statusText: String = {
            switch status {
            case .online: return "Çevrimiçi (RDP Hazır)"
            case .offline: return "Çevrimdışı"
            case .checking: return "Kontrol ediliyor..."
            }
        }()

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(statusColor)
                    .frame(width: 11, height: 11)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pc.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("\(pc.targetHost):\(pc.port)  \(pc.osInfo)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()

                Button(action: { editingPc = pc }) {
                    Image(systemName: "pencil")
                        .foregroundColor(TeknoNusColors.electricBlue)
                }
                Button(action: { store.deletePc(pc) }) {
                    Image(systemName: "trash")
                        .foregroundColor(TeknoNusColors.statusRed)
                }
            }

            HStack {
                Text(statusText)
                    .font(.caption.bold())
                    .foregroundColor(statusColor)

                Spacer()

                Button(action: { launchDirectRdp(pc) }) {
                    HStack(spacing: 6) {
                        Image(systemName: "airplayvideo")
                        Text("Bağlan")
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(TeknoNusColors.cyberBlue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(TeknoNusColors.navyCardSurface))
    }

    private func launchDirectRdp(_ pc: RemotePc) {
        let encodedUser = pc.username.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? pc.username
        let rdpString = "rdp://full%20address=s:\(pc.targetHost):\(pc.port)&username=s:\(encodedUser)&audiomode=i:0&disable%20themes=i:0"
        guard let url = URL(string: rdpString) else { return }

        if UIApplication.shared.canOpenURL(url) {
            store.markConnected(pc)
            UIApplication.shared.open(url)
        } else {
            alertMessage = "iPhone'unuzda 'Windows App Mobile' yüklü değil. Yüksek FPS ve tam ölçekli masaüstü erişimi için App Store'dan ücretsiz yükleyin."
        }
    }
}