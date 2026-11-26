import UIKit

/// Single place to change look & feel (designs are still in progress).
enum Theme {
    static let accent = UIColor(red: 0.13, green: 0.13, blue: 0.16, alpha: 1)
    static let card = UIColor.secondarySystemBackground
    static let radius: CGFloat = 14
}

enum Format {
    static func price(_ value: Double) -> String { value.formatted(.currency(code: "USD")) }
    static func rating(_ r: Rating) -> String { String(format: "★ %.1f", r.rate) }
}
