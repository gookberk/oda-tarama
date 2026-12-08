import Foundation

enum Screen: Equatable {
    case home
    case scan
    case result
    case walk
    case saved
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var screen: Screen = .home
    @Published var snapshot: ScanSnapshot?
}

struct ScanMetrics: Codable, Equatable, Hashable {
    var floorAreaM2: Double
    var usedPolygon: Bool
    var bboxLengthM: Double
    var bboxWidthM: Double
    var bboxAreaM2: Double
    var wallCount: Int
    var doorCount: Int
    var windowCount: Int
    var floorCount: Int
    var objectCount: Int
    var polygonVertexCount: Int
}

struct ScanSnapshot: Identifiable, Equatable {
    let id: UUID
    var createdAt: Date
    var metrics: ScanMetrics
    var usdzURL: URL
    var capturedRoomURL: URL?
    var isSaved: Bool
}

struct ScanRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var createdAt: Date
    var metrics: ScanMetrics

    var folderName: String { id.uuidString }
}
