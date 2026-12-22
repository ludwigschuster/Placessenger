import SwiftUI

/// Dezente, leicht unregelmäßige Höhenlinien als wiederkehrendes Designelement.
struct TopographicLines: Shape {
    var rings: Int = 9

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = max(rect.width, rect.height) * 0.75
        let steps = 120

        for ring in 0..<rings {
            let base = maxRadius * CGFloat(ring + 1) / CGFloat(rings)
            for step in 0...steps {
                let angle = Double(step) / Double(steps) * 2 * Double.pi
                let wobble = sin(angle * 3 + Double(ring) * 0.6) * 0.08
                    + sin(angle * 5 - Double(ring)) * 0.04
                let radius = base * (1 + CGFloat(wobble))
                let point = CGPoint(
                    x: center.x + radius * CGFloat(cos(angle)),
                    y: center.y + radius * CGFloat(sin(angle)) * 0.8
                )
                if step == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.closeSubpath()
        }
        return path
    }
}
