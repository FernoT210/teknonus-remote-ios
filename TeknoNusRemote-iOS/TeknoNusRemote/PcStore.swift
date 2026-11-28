import Foundation
import SwiftUI

final class PcStore: ObservableObject {
    @Published var pcs: [RemotePc] = []
    @Published var statuses: [UUID: OnlineStatus] = [:]
    @Published var tailscaleStatus: TailscaleStatus = TailscaleNetworkMonitor.checkTailscaleStatus()
    @Published var settings: AppSettings = AppSettings()

    private let pcsKey = "teknonus_ios_pcs"
    private let settingsKey = "teknonus_ios_settings"

    init() {
        loadData()
        refreshAll()
    }

    func loadData() {
        if let data = UserDefaults.standard.data(forKey: pcsKey),
           let decoded = try? JSONDecoder().decode([RemotePc].self, from: data) {
            pcs = decoded
        }
        if let sData = UserDefaults.standard.data(forKey: settingsKey),
           let sDecoded = try? JSONDecoder().decode(AppSettings.self, from: sData) {
            settings = sDecoded
        }
    }

    private func persistPcs() {
        if let data = try? JSONEncoder().encode(pcs) {
            UserDefaults.standard.set(data, forKey: pcsKey)
        }
    }

    func saveSettings(_ newSettings: AppSettings) {
        settings = newSettings
        if let data = try? JSONEncoder().encode(newSettings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    func refreshAll() {
        tailscaleStatus = TailscaleNetworkMonitor.checkTailscaleStatus()
        for pc in pcs {
            statuses[pc.id] = .checking
            TailscaleNetworkMonitor.probeTcpPort(host: pc.targetHost, port: pc.port) { [weak self] reachable, _ in
                self?.statuses[pc.id] = reachable ? .online : .offline
            }
        }
    }

    func saveOrUpdatePc(id: UUID?, name: String, ip: String, dns: String, port: Int, username: String, password: String) {
        let targetId = id ?? UUID()
        if !password.isEmpty {
            KeychainManager.savePassword(password, for: targetId.uuidString)
        }

        if let idx = pcs.firstIndex(where: { $0.id == targetId }) {
            pcs[idx].name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            pcs[idx].tailscaleIp = ip.trimmingCharacters(in: .whitespacesAndNewlines)
            pcs[idx].magicDns = dns.trimmingCharacters(in: .whitespacesAndNewlines)
            pcs[idx].port = port
            pcs[idx].username = username.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            let newPc = RemotePc(
                id: targetId,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                tailscaleIp: ip.trimmingCharacters(in: .whitespacesAndNewlines),
                magicDns: dns.trimmingCharacters(in: .whitespacesAndNewlines),
                port: port,
                username: username.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            pcs.append(newPc)
        }
        persistPcs()
        refreshAll()
    }

    func deletePc(_ pc: RemotePc) {
        KeychainManager.deletePassword(for: pc.id.uuidString)
        pcs.removeAll { $0.id == pc.id }
        persistPcs()
    }

    func markConnected(_ pc: RemotePc) {
        if let idx = pcs.firstIndex(where: { $0.id == pc.id }) {
            pcs[idx].lastConnected = Date()
            persistPcs()
        }
    }
}