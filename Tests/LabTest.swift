import SwiftUI

@main
struct LabTest {
    static func main() {
        let eps: CGFloat = 1e-9
        let reference = [CGPoint.zero, CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1)]
        for (p, expected) in zip(reference, LabMath.anchors) {
            let fitted = LabMath.predict(p.x, p.y)
            precondition(LabMath.length([fitted, expected]) < eps)
        }
        let q = LabMath.predict(1, 1)
        precondition(abs(q.x - 0.8) < eps && abs(q.y - 0.74) < eps)
        precondition(abs(LabMath.length([q, CGPoint(x: 0.83, y: 0.78)]) - 0.05) < eps)
        precondition(LabMath.length([q, q]) == 0)
        precondition(LabMath.targets.count == 4)
        for p in LabMath.targets {
            let route = LabMath.route(to: p)
            precondition(route.first == LabMath.start && route.last == p)
            precondition(route.count == 4 && route[0].y == route[1].y)
            precondition(route[1].x == route[2].x && route[2].y == route[3].y)
            let expected = abs(p.x - LabMath.start.x) + abs(p.y - LabMath.start.y)
            precondition(abs(LabMath.length(route) - expected) < eps)
            precondition(route.allSatisfy { (0...1).contains($0.x) && (0...1).contains($0.y) })
        }
        print("四点拟合与虚拟路线测试通过")
    }
}
