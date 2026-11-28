import Foundation
import Network
import Darwin

struct TailscaleStatus {
    let isVpnActive: Bool
    let localTailscaleIp: String?
    let statusMessage: String
}

final class TailscaleNetworkMonitor {
    static func checkTailscaleStatus() -> TailscaleStatus {
        if let ip = findTailscaleInterfaceIp() {
            return TailscaleStatus(
                isVpnActive: true,
                localTailscaleIp: ip,
                statusMessage: "Tailscale Güvenli Ağı Aktif (\(ip))"
            )
        } else {
            return TailscaleStatus(
                isVpnActive: false,
                localTailscaleIp: nil,
                statusMessage: "Tailscale VPN kapalı! iPhone'da Tailscale uygulamasını açın."
            )
        }
    }

    private static func findTailscaleInterfaceIp() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            let flags = Int32(current.pointee.ifa_flags)
            let isUp = (flags & IFF_UP) == IFF_UP
            let isLoopback = (flags & IFF_LOOPBACK) == IFF_LOOPBACK

            if isUp && !isLoopback, let addr = current.pointee.ifa_addr, addr.pointee.sa_family == UInt8(AF_INET) {
                var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                let result = getnameinfo(
                    addr,
                    socklen_t(addr.pointee.sa_len),
                    &hostname,
                    socklen_t(hostname.count),
                    nil,
                    0,
                    NI_NUMERICHOST
                )
                if result == 0 {
                    let ip = String(cString: hostname)
                    if isTailscaleCgnatIp(ip) {
                        return ip
                    }
                }
            }
            ptr = current.pointee.ifa_next
        }
        return nil
    }

    private static func isTailscaleCgnatIp(_ ip: String) -> Bool {
        let parts = ip.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 4 else { return false }
        return parts[0] == 100 && (64...127).contains(parts[1])
    }

    static func probeTcpPort(host: String, port: Int, timeoutSeconds: Double = 2.5, completion: @escaping (Bool, Int) -> Void) {
        let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let nwPort = NWEndpoint.Port(rawValue: UInt16(port)) else {
            completion(false, -1)
            return
        }

        let connection = NWConnection(host: NWEndpoint.Host(trimmed), port: nwPort, using: .tcp)
        let queue = DispatchQueue(label: "com.teknonus.probe.\(UUID().uuidString)")
        let startTime = Date()
        var finished = false
        let lock = NSLock()

        func finish(_ success: Bool) {
            lock.lock()
            defer { lock.unlock() }
            guard !finished else { return }
            finished = true
            let latencyMs = Int(Date().timeIntervalSince(startTime) * 1000)
            connection.cancel()
            DispatchQueue.main.async {
                completion(success, success ? latencyMs : -1)
            }
        }

        connection.stateUpdateHandler = { state in
            switch state {
            case .ready:
                finish(true)
            case .failed(_), .cancelled:
                finish(false)
            default:
                break
            }
        }

        connection.start(queue: queue)
        queue.asyncAfter(deadline: .now() + timeoutSeconds) {
            finish(false)
        }
    }
}