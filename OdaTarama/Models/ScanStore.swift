import Foundation
import RoomPlan

@MainActor
final class ScanStore: ObservableObject {
    @Published private(set) var records: [ScanRecord] = []

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private var rootURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("OdaTarama", isDirectory: true)
    }

    private var indexURL: URL {
        rootURL.appendingPathComponent("index.json")
    }

    private var cacheRoot: URL {
        fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("OdaTaramaPending", isDirectory: true)
    }

    init() {
        loadIndex()
    }

    func makePendingSnapshot(from room: CapturedRoom) throws -> ScanSnapshot {
        let id = UUID()
        let folder = cacheRoot.appendingPathComponent(id.uuidString, isDirectory: true)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let usdzURL = folder.appendingPathComponent("room.usdz")
        let capturedURL = folder.appendingPathComponent("captured-room.json")
        if fileManager.fileExists(atPath: usdzURL.path) {
            try fileManager.removeItem(at: usdzURL)
        }
        try room.export(to: usdzURL)
        var encodedRoomURL: URL?
        if let encoded = try? encoder.encode(room) {
            try encoded.write(to: capturedURL, options: .atomic)
            encodedRoomURL = capturedURL
        }
        return ScanSnapshot(
            id: id,
            createdAt: Date(),
            metrics: FloorArea.metrics(from: room),
            usdzURL: usdzURL,
            capturedRoomURL: encodedRoomURL,
            isSaved: false
        )
    }

    func save(_ snapshot: ScanSnapshot) throws -> ScanSnapshot {
        try fileManager.createDirectory(at: rootURL, withIntermediateDirectories: true)
        let destination = rootURL.appendingPathComponent(snapshot.id.uuidString, isDirectory: true)
        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)

        let destUSDZ = destination.appendingPathComponent("room.usdz")
        if fileManager.fileExists(atPath: snapshot.usdzURL.path) {
            try fileManager.copyItem(at: snapshot.usdzURL, to: destUSDZ)
        }
        if let captured = snapshot.capturedRoomURL, fileManager.fileExists(atPath: captured.path) {
            try fileManager.copyItem(
                at: captured,
                to: destination.appendingPathComponent("captured-room.json")
            )
        }

        let record = ScanRecord(id: snapshot.id, createdAt: snapshot.createdAt, metrics: snapshot.metrics)
        let metaURL = destination.appendingPathComponent("meta.json")
        try encoder.encode(record).write(to: metaURL, options: .atomic)

        records.removeAll { $0.id == record.id }
        records.insert(record, at: 0)
        try persistIndex()

        var saved = snapshot
        saved.usdzURL = destUSDZ
        saved.isSaved = true
        return saved
    }

    func snapshot(for record: ScanRecord) -> ScanSnapshot? {
        let folder = rootURL.appendingPathComponent(record.folderName, isDirectory: true)
        let usdz = folder.appendingPathComponent("room.usdz")
        guard fileManager.fileExists(atPath: usdz.path) else { return nil }
        let captured = folder.appendingPathComponent("captured-room.json")
        return ScanSnapshot(
            id: record.id,
            createdAt: record.createdAt,
            metrics: record.metrics,
            usdzURL: usdz,
            capturedRoomURL: fileManager.fileExists(atPath: captured.path) ? captured : nil,
            isSaved: true
        )
    }

    func delete(_ record: ScanRecord) {
        let folder = rootURL.appendingPathComponent(record.folderName, isDirectory: true)
        try? fileManager.removeItem(at: folder)
        records.removeAll { $0.id == record.id }
        try? persistIndex()
    }

    func clearPending(except keepID: UUID? = nil) {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: cacheRoot,
            includingPropertiesForKeys: nil
        ) else { return }
        for url in contents {
            if url.lastPathComponent == keepID?.uuidString { continue }
            try? fileManager.removeItem(at: url)
        }
    }

    private func loadIndex() {
        guard let data = try? Data(contentsOf: indexURL),
              let decoded = try? decoder.decode([ScanRecord].self, from: data)
        else {
            records = []
            return
        }
        records = decoded.sorted { $0.createdAt > $1.createdAt }
    }

    private func persistIndex() throws {
        try fileManager.createDirectory(at: rootURL, withIntermediateDirectories: true)
        let data = try encoder.encode(records)
        try data.write(to: indexURL, options: .atomic)
    }
}
