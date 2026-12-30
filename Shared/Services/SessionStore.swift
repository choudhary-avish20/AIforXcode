import Foundation

final class SessionStore {
    
    private let sessionsDirectory: URL

    init(directory: URL = SharedContainer.containerURL.appendingPathComponent("Sessions")) {
        sessionsDirectory = directory
    }

    private func fileURL(
        for id: ConversationID
    ) -> URL {
        sessionsDirectory
            .appendingPathComponent(id.rawValue)
            .appendingPathExtension("json")
    }
    
    func save(
        _ session: ConversationSession
    ) throws {

        try FileManager.default.createDirectory(at: sessionsDirectory, withIntermediateDirectories: true)
        let encoder = JSONEncoder()

        encoder.outputFormatting = [.prettyPrinted]

        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(session)

        try data.write(
            to: fileURL(for: session.id),
            options: .atomic
        )
    }
    
    func load(
        id: ConversationID
    ) throws -> ConversationSession {

        let data = try Data(
            contentsOf: fileURL(for: id)
        )

        let decoder = JSONDecoder()

        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(
            ConversationSession.self,
            from: data
        )
    }
    
    func exists(
        id: ConversationID
    ) -> Bool {

        FileManager.default.fileExists(
            atPath: fileURL(for: id).path
        )
    }
    
    func delete(
        id: ConversationID
    ) throws {
        try FileManager.default.removeItem(
            at: fileURL(for: id)
        )
    }
    
    func deleteAll() throws {
        let manager = FileManager.default
        guard manager.fileExists(atPath: sessionsDirectory.path) else { return }
        let files = try manager.contentsOfDirectory(at: sessionsDirectory, includingPropertiesForKeys: nil)
        for file in files where file.pathExtension == "json" {
            try manager.removeItem(at: file)
        }
    }

    func loadAll() -> [ConversationSession] {
        let manager = FileManager.default
        guard let files = try? manager.contentsOfDirectory(
            at: sessionsDirectory,
            includingPropertiesForKeys: nil
        ) else {
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return files.compactMap {
            guard
                let data = try? Data(contentsOf: $0),
                let session = try? decoder.decode(
                    ConversationSession.self,
                    from: data
                )
            else {
                return nil
            }
            return session
        }
    }
}
