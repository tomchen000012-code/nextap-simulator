import Foundation

@main
struct MotionTest {
    static func main() {
        var m = Motion()
        precondition(m.point == .center && m.trail == [.center])
        for (code, dir) in [(123, Direction.left), (0, .left), (124, .right), (2, .right),
                            (125, .front), (1, .front), (126, .rear), (13, .rear)] {
            precondition(Direction.fromKey(UInt16(code)) == dir)
        }
        precondition(Direction.fromKey(24) == nil)
        precondition(Stick.dial(0, 0) == nil && Stick.dial(0, 145) == nil)
        precondition(Stick.dial(0, .nan) == nil && Stick.dial(12, 0) == nil)
        let diagonal = Stick.dial(90, 90)!
        precondition(abs(hypot(diagonal.x, diagonal.y) - 1) < 1e-9)

        m.start(.key(2), .arrow(.right))
        precondition(m.point == Position(x: 204, y: 120))
        m.tick(0.05)
        m.release(.key(2))
        m.tick(0.05)
        precondition(m.point.x == 204 && m.vector == nil)
        m.start(.key(2), .arrow(.right))
        for _ in 0..<8 { m.tick(0.05) }
        precondition(m.point.x > 208)
        m.start(.dial, .arrow(.front))
        m.release(.key(2))
        precondition(m.source == .dial)
        m.release(.dial)
        precondition(m.source == nil)

        m.reset()
        m.direct = true
        m.start(.key(1), .arrow(.front), fine: true)
        precondition(m.point == .center)
        m.tick(10000)
        precondition(abs(m.point.y - 120.6) < 1e-8)
        m.togglePause()
        let still = m.point
        m.start(.dial, .arrow(.right))
        m.tick(0.03)
        precondition(m.point == still && m.paused && m.vector == nil)
        m.togglePause()
        m.tick(0.03)
        precondition(m.point == still && !m.paused)
        m.start(.dial, diagonal)
        for _ in 0..<500 { m.tick(0.04) }
        precondition(m.point == Position(x: 400, y: 240))
        for i in 0..<1200 {
            m.start(.dial, .arrow(i.isMultiple(of: 2) ? .left : .right))
            m.tick(0.02)
        }
        precondition(m.trail.count == 600 && m.trail.allSatisfy { $0.onStage })
        m.clear()
        precondition(m.trail == [m.point] && m.source == nil)
        m.reset()
        m.start(.dial, Stick(x: .nan, y: 0))
        precondition(m.vector == nil && m.point == .center)
        print("摇杆与键盘、步长、连续移动、松手、暂停、精调、边界与轨迹测试通过")
    }
}
