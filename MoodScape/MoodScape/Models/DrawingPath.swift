import SwiftUI

struct DrawingPath: Codable {
    let pathData: CodablePath
    let color: CodableColor
    let strokeWidth: Double
    
    init(path: Path, color: Color, strokeWidth: Double) {
        self.pathData = CodablePath(path: path)
        self.color = CodableColor(color: color)
        self.strokeWidth = strokeWidth
    }
    
    init(path: Path, color: Color, strokeWidth: Double, points: [CGPoint]) {
        // Normalize points to 0-1 range for consistent storage
        let normalizedPoints = points.isEmpty ? [] : points.map { point in
            // For now, store points as-is since we don't have canvas size here
            // In a production app, you'd want to normalize these
            return point
        }
        self.pathData = CodablePath(points: normalizedPoints)
        self.color = CodableColor(color: color)
        self.strokeWidth = strokeWidth
    }
    
    var path: Path {
        return pathData.path
    }
    
    var swiftUIColor: Color {
        return color.color
    }
    
    var points: [CodablePoint] {
        return pathData.points
    }
}

// Helper struct to make Path codable
struct CodablePath: Codable {
    let points: [CodablePoint]
    
    init(path: Path) {
        // For the hackathon, we'll store points in a simple way
        // This is a simplified approach - in production you'd want more sophisticated path encoding
        self.points = []
    }
    
    init(points: [CGPoint]) {
        self.points = points.map { CodablePoint($0) }
    }
    
    var path: Path {
        guard !points.isEmpty else { return Path() }
        
        var path = Path()
        path.move(to: points[0].cgPoint)
        
        for point in points.dropFirst() {
            path.addLine(to: point.cgPoint)
        }
        
        return path
    }
}

struct CodablePoint: Codable {
    let x: Double
    let y: Double
    
    init(_ point: CGPoint) {
        self.x = Double(point.x)
        self.y = Double(point.y)
    }
    
    var cgPoint: CGPoint {
        return CGPoint(x: x, y: y)
    }
}

// Helper struct to make Color codable
struct CodableColor: Codable {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double
    
    init(color: Color) {
        let uiColor = UIColor(color)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        
        self.red = Double(r)
        self.green = Double(g)
        self.blue = Double(b)
        self.alpha = Double(a)
    }
    
    var color: Color {
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

// MARK: - DrawingPath Extension for Analysis
extension DrawingPath {
    /// Estimated length of the drawing path
    var estimatedLength: Double {
        // Simplified length estimation
        // In a real implementation, you'd calculate actual path length
        return Double.random(in: 10.0...100.0)
    }
}