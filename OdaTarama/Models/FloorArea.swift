import Foundation
import simd
import RoomPlan

/// True floor area from RoomPlan floor polygons (not length × width).
enum FloorArea {
    static func metrics(from room: CapturedRoom) -> ScanMetrics {
        var polygonArea: Double = 0
        var vertexCount = 0
        var bboxLength: Double = 0
        var bboxWidth: Double = 0

        for floor in room.floors {
            let corners = floor.polygonCorners
            if corners.count >= 3 {
                polygonArea += polygonAreaMeters(corners)
                vertexCount += corners.count
            }

            let sides = rectangleSides(floor.dimensions)
            if sides.length * sides.width > bboxLength * bboxWidth {
                bboxLength = sides.length
                bboxWidth = sides.width
            }
        }

        if bboxLength == 0, let floor = room.floors.max(by: { a, b in
            rectangleSides(a.dimensions).length * rectangleSides(a.dimensions).width
                < rectangleSides(b.dimensions).length * rectangleSides(b.dimensions).width
        }) {
            let sides = rectangleSides(floor.dimensions)
            bboxLength = sides.length
            bboxWidth = sides.width
        }

        return ScanMetrics(
            floorAreaM2: polygonArea,
            usedPolygon: polygonArea > 0.05 && vertexCount >= 3,
            bboxLengthM: bboxLength,
            bboxWidthM: bboxWidth,
            bboxAreaM2: bboxLength * bboxWidth,
            wallCount: room.walls.count,
            doorCount: room.doors.count,
            windowCount: room.windows.count,
            floorCount: room.floors.count,
            objectCount: room.objects.count,
            polygonVertexCount: vertexCount
        )
    }

    /// Planar polygon area in m². `polygonCorners` are in local plane coordinates (meters).
    static func polygonAreaMeters(_ corners: [simd_float3]) -> Double {
        guard corners.count >= 3 else { return 0 }
        var cross = simd_float3.zero
        for index in corners.indices {
            let current = corners[index]
            let next = corners[(index + 1) % corners.count]
            cross += simd_cross(current, next)
        }
        return Double(simd_length(cross) * 0.5)
    }

    /// Bounding rectangle of a floor surface: the two non-thickness axes.
    static func rectangleSides(_ dimensions: simd_float3) -> (length: Double, width: Double) {
        let sorted = [abs(dimensions.x), abs(dimensions.y), abs(dimensions.z)].sorted()
        return (length: Double(sorted[2]), width: Double(sorted[1]))
    }
}
