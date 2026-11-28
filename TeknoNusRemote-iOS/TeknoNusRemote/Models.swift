import Foundation

enum OnlineStatus {
    case online
    case offline
    case checking
}

struct RemotePc: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var tailscaleIp: String
    var magicDns: String = ""
    var port: Int = 3389
    var username: String
    var osInfo: String = "Windows 10/11 Pro (RDP)"
    var lastConnected: Date? = nil

    var targetHost: String {
        let ip = tailscaleIp.trimmingCharacters(in: .whitespacesAndNewlines)
        return ip.isEmpty ? magicDns.trimmingCharacters(in: .whitespacesAndNewlines) : ip
    }
}

struct AppSettings: Codable {
    var darkTheme: Bool = true
    var autoReconnect: Bool = true
    var connectionQuality: String = "Yüksek (Otomatik DPI)"
}