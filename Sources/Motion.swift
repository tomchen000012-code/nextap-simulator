import Foundation

enum Direction: String, CaseIterable {
    case rear="后", right="右", front="前", left="左"
    var delta:(Int,Int) {
        switch self {case .rear:return (0,-1);case .front:return (0,1);case .right:return (1,0);case .left:return (-1,0)}
    }
    var symbol:String {
        switch self {case .rear:return "chevron.up";case .front:return "chevron.down";case .right:return "chevron.right";case .left:return "chevron.left"}
    }
    static func fromKey(_ code:UInt16)->Direction? {
        switch code {
        case 123,0:return .left
        case 124,2:return .right
        case 125,1:return .front
        case 126,13:return .rear
        default:return nil
        }
    }
    static func hit(_ dx:Double,_ dy:Double,radius:Double)->Direction? {
        let len=hypot(dx,dy)
        guard radius>0, len>=0.20*radius, len<=radius, abs(abs(dx)-abs(dy))>len*0.10 else {return nil}
        if abs(dx)>abs(dy) {return dx>0 ? .right:.left}
        return dy>0 ? .front:.rear
    }
}

struct Position: Equatable {
    let x: Double
    let y: Double
    static let center = Position(x: 200, y: 120)
    var onStage: Bool { (0...400).contains(x) && (0...240).contains(y) }
}

struct Stick: Equatable {
    let x: Double
    let y: Double

    static func dial(_ dx: Double, _ dy: Double) -> Stick? {
        let distance = hypot(dx, dy)
        guard distance > 12, distance <= 144 else { return nil }
        let gain = min(1, (distance - 12) / 80)
        return Stick(x: dx / distance * gain, y: dy / distance * gain)
    }

    static func arrow(_ direction: Direction) -> Stick {
        let (x, y) = direction.delta
        return Stick(x: Double(x), y: Double(y))
    }
}

enum Input: Equatable {
    case key(UInt16)
    case dial
}

/// All coordinates are abstract drawing units. There is no hardware layer.
struct Motion {
    private(set) var point = Position.center
    private(set) var trail = [Position.center]
    private(set) var source: Input?
    private(set) var vector: Stick?
    private(set) var paused = false
    private(set) var fine = false
    var step = 4
    var speed = 72.0
    var direct = false
    private var hold = 0.0

    mutating func start(_ input: Input, _ stick: Stick, fine: Bool = false) {
        let magnitude = hypot(stick.x, stick.y)
        guard !paused, magnitude > 0, magnitude <= 1.000001 else { stop(); return }
        let fresh = source != input
        source = input
        vector = stick
        self.fine = fine
        if fresh {
            hold = direct ? 0 : 0.18
            if !direct { move(distance: fine ? 1 : Double(step)) }
        }
    }

    mutating func tick(_ seconds: Double) {
        guard vector != nil, !paused, seconds.isFinite, seconds > 0 else { return }
        // Cap a delayed frame so waking the computer never replays elapsed motion.
        let dt = min(seconds, 0.05)
        let moving = max(0, dt - hold)
        hold = max(0, hold - dt)
        if moving > 0 { move(distance: (fine ? 12 : speed) * moving) }
    }

    private mutating func move(distance: Double) {
        guard let v = vector, distance.isFinite, distance > 0 else { return }
        let next = Position(x: min(400, max(0, point.x + v.x * distance)),
                            y: min(240, max(0, point.y + v.y * distance)))
        guard next != point else { return }
        point = next
        trail.append(next)
        if trail.count > 600 { trail.removeFirst(trail.count - 600) }
    }

    mutating func release(_ input: Input) {
        if source == input { stop() }
    }
    mutating func stop() {
        source = nil
        vector = nil
        fine = false
        hold = 0
    }
    mutating func togglePause() { stop(); paused.toggle() }
    mutating func reset() { stop(); point = .center; trail = [point] }
    mutating func clear() { stop(); trail = [point] }
}
