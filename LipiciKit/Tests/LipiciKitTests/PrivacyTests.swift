import Foundation
import Testing

/// Reads the source code of the app, to be sure that nobody adds a way out for copied text by accident.
@Suite("Privacy")
struct PrivacyTests {
    @Test("COPY-14: the app has no code that writes files, writes logs or uses the network")
    func noWayOut() throws {
        let folder = URL(filePath: #filePath).deletingLastPathComponent()
            .appending(path: "../../Sources/LipiciKit").standardizedFileURL
        let files = try #require(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil))
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        try #require(files.count > 20)

        let forbidden = [
            "Logger(", "os_log", "NSLog", "print(", "debugPrint(", "dump(", ".write(to", "FileHandle", "OutputStream",
            "createFile", "NSKeyedArchiver", "CoreData", "SwiftData", "URLSession", "import Network", "CFSocket",
            "NSUbiquitousKeyValueStore", "CloudKit",
        ]
        for file in files {
            let code = try String(contentsOf: file, encoding: .utf8)
            for word in forbidden {
                #expect(!code.contains(word), "\(file.lastPathComponent) contains \(word)")
            }
        }
    }
}
