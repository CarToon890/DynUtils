import Foundation
import Security

/// Keeps the snow on each display between runs of the app.
enum SnowStore {
    private struct File: Codable {
        var login: String
        var displays: [String: SavedSnow]
    }

    private static let key = "stillroom.snow.v1"

    static func load() -> [String: SavedSnow] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [:] }
        return decode(data, login: login)
    }

    static func save(_ displays: [String: SavedSnow]) {
        guard let data = encode(displays, login: login) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func encode(_ displays: [String: SavedSnow], login: String) -> Data? {
        try? JSONEncoder().encode(File(login: login, displays: displays))
    }

    static func decode(_ data: Data, login: String) -> [String: SavedSnow] {
        guard let file = try? JSONDecoder().decode(File.self, from: data) else { return [:] }
        guard file.login != login else { return file.displays }
        return file.displays.mapValues { saved in
            var saved = saved
            saved.forgetWindows()
            return saved
        }
    }

    /// Differs after a restart or a new login, when macOS starts numbering windows again.
    private static let login: String = {
        var size = 0
        sysctlbyname("kern.bootsessionuuid", nil, &size, nil, 0)
        var boot = [UInt8](repeating: 0, count: size)
        sysctlbyname("kern.bootsessionuuid", &boot, &size, nil, 0)
        var session = SecuritySessionId()
        var attributes = SessionAttributeBits()
        SessionGetInfo(callerSecuritySession, &session, &attributes)
        return String(decoding: boot.prefix { $0 != 0 }, as: UTF8.self) + "/\(session)"
    }()
}
