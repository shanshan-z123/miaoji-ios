import Foundation
import Network

/// 极简本地 HTTP 服务：把包内的 WebAssets 目录通过 127.0.0.1 暴露给 WKWebView。
/// 走 http:// 而不是 file://，这样 localStorage / IndexedDB 才能稳定持久化（账目不会丢）。
final class LocalServer {

    static let shared = LocalServer()

    private let queue = DispatchQueue(label: "com.miaoji.localserver")
    private var listener: NWListener?
    private var root = URL(fileURLWithPath: "/")
    private(set) var port: UInt16 = 0

    func start(rootDirectory: URL, preferredPort: UInt16 = 8787, completion: @escaping (UInt16) -> Void) {
        root = rootDirectory
        listener?.cancel()
        listener = nil

        let preferred = NWEndpoint.Port(rawValue: preferredPort) ?? .any
        startListener(on: preferred) { ok in
            if ok {
                completion(self.port)
                return
            }
            self.startListener(on: .any) { _ in
                completion(self.port)
            }
        }
    }

    private func startListener(on port: NWEndpoint.Port, attempt: @escaping (Bool) -> Void) {
        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        guard let l = try? NWListener(using: params, on: port) else {
            attempt(false)
            return
        }

        var settled = false
        l.stateUpdateHandler = { state in
            guard !settled else { return }
            switch state {
            case .ready:
                settled = true
                self.port = l.port?.rawValue ?? 0
                attempt(self.port != 0)
            case .failed, .cancelled:
                settled = true
                attempt(false)
            default:
                break
            }
        }
        l.newConnectionHandler = { [weak self] connection in
            self?.accept(connection)
        }
        listener = l
        l.start(queue: queue)
    }

    private func accept(_ connection: NWConnection) {
        connection.start(queue: queue)
        read(connection, buffer: Data())
    }

    private func read(_ connection: NWConnection, buffer: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 64 * 1024) { data, _, isComplete, error in
            var acc = buffer
            if let d = data { acc.append(d) }

            if let end = acc.range(of: Data("\r\n\r\n".utf8)) {
                let head = acc.subdata(in: 0..<end.lowerBound)
                self.respond(connection, head: head)
                return
            }
            if error != nil || isComplete || acc.count > 128 * 1024 {
                connection.cancel()
                return
            }
            self.read(connection, buffer: acc)
        }
    }

    private func respond(_ connection: NWConnection, head: Data) {
        let text = String(decoding: head, as: UTF8.self)
        let firstLine = text.components(separatedBy: "\r\n").first ?? ""
        let parts = firstLine.components(separatedBy: " ")
        var path = parts.count > 1 ? parts[1] : "/"
        if let q = path.firstIndex(of: "?") { path = String(path[..<q]) }
        if let decoded = path.removingPercentEncoding { path = decoded }
        if path.isEmpty || path == "/" { path = "/index.html" }

        let relative = path.hasPrefix("/") ? String(path.dropFirst()) : path
        var body: Data?
        var mime = "application/octet-stream"

        if !relative.contains("..") {
            let fileURL = root.appendingPathComponent(relative)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                body = try? Data(contentsOf: fileURL)
                mime = LocalServer.mimeType(for: fileURL.path)
            }
        }

        let status = body == nil ? "404 Not Found" : "200 OK"
        var header = "HTTP/1.1 \(status)\r\n"
        header += "Content-Type: \(mime)\r\n"
        header += "Content-Length: \(body?.count ?? 0)\r\n"
        header += "Cache-Control: no-cache\r\n"
        header += "Connection: close\r\n\r\n"

        var out = Data(header.utf8)
        if let b = body { out.append(b) }

        connection.send(content: out, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private static func mimeType(for path: String) -> String {
        switch (path as NSString).pathExtension.lowercased() {
        case "html", "htm": return "text/html; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "js", "mjs": return "application/javascript; charset=utf-8"
        case "json", "webmanifest": return "application/json; charset=utf-8"
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif": return "image/gif"
        case "svg": return "image/svg+xml"
        case "webp": return "image/webp"
        case "woff2": return "font/woff2"
        case "txt", "md": return "text/plain; charset=utf-8"
        default: return "application/octet-stream"
        }
    }
}
