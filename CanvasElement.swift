import SwiftUI

enum CanvasElementKind: String, CaseIterable, Identifiable, Codable {
    case rectangle, ellipse, text
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .rectangle: return "rectangle"
        case .ellipse: return "circle"
        case .text: return "textformat"
        }
    }
}

struct CanvasElement: Identifiable, Codable, Equatable {
    var id = UUID()
    var kind: CanvasElementKind
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var fillHex: String
    var text: String = "Text"

    static func starter() -> [CanvasElement] {
        [
            CanvasElement(kind: .rectangle, x: 48, y: 54, width: 150, height: 92, fillHex: "#6D65E8"),
            CanvasElement(kind: .text, x: 66, y: 166, width: 190, height: 38, fillHex: "#F4F4F7", text: "Hello, Widgetworks")
        ]
    }
}
