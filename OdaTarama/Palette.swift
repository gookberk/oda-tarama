import SwiftUI

enum Palette {
    static let bg = Color(red: 0.039, green: 0.043, blue: 0.055)
    static let bgElevated = Color(red: 0.078, green: 0.086, blue: 0.106)
    static let surface = Color(red: 0.110, green: 0.118, blue: 0.141)
    static let gold = Color(red: 0.831, green: 0.706, blue: 0.455)
    static let goldSoft = Color(red: 0.831, green: 0.706, blue: 0.455).opacity(0.16)
    static let cream = Color(red: 0.941, green: 0.922, blue: 0.871)
    static let muted = Color(red: 0.557, green: 0.545, blue: 0.510)
    static let ink = Color(red: 0.078, green: 0.071, blue: 0.051)
    static let line = Color.white.opacity(0.08)
    static let danger = Color(red: 0.90, green: 0.42, blue: 0.38)
}

enum Formatters {
    static let tr = Locale(identifier: "tr_TR")

    static func area(_ value: Double, digits: Int = 1) -> String {
        number(value, digits: digits)
    }

    static func meters(_ value: Double) -> String {
        number(value, digits: 2)
    }

    static func number(_ value: Double, digits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = tr
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = digits
        formatter.maximumFractionDigits = digits
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(digits)f", value)
    }

    static func dateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = tr
        formatter.timeZone = TimeZone(identifier: "Europe/Istanbul")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
