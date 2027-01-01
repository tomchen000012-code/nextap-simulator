import SwiftUI

/// A read-only plot of controller positions. The origin is at the upper left.
struct Stage: View {
    let point: Position?
    let trail: [Position]
    let tint: Color

    private let steel = Color(red: 0.62, green: 0.74, blue: 0.84)
    private let panel = RoundedRectangle(cornerRadius: 11, style: .continuous)

    var body: some View {
        Canvas { context, size in
            let scale = min((size.width - 62) / 400, (size.height - 36) / 240)
            guard scale > 0 else { return }
            let plot = CGRect(x: size.width / 2 - 200 * scale, y: size.height / 2 - 120 * scale,
                              width: 400 * scale, height: 240 * scale)
            grid(&context, plot, scale)

            // Positions use a virtual grid, with the origin at the upper left.
            func mapped(_ p: Position) -> CGPoint {
                CGPoint(x: plot.minX + CGFloat(p.x) * scale,
                        y: plot.minY + CGFloat(p.y) * scale)
            }
            var path = Path()
            var connected = false
            for p in trail {
                guard p.onStage else { connected = false; continue }
                if connected { path.addLine(to: mapped(p)) } else { path.move(to: mapped(p)) }
                connected = true
            }
            context.stroke(path, with: .color(tint.opacity(0.48)),
                           style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
            if let p = point, p.onStage { reticle(&context, mapped(p), plot) }
        }
        .background(Color(red: 12/255, green: 18/255, blue: 25/255))
        .clipShape(panel)
        .overlay(panel.strokeBorder(steel.opacity(0.16)))
        .accessibilityLabel("虚拟轨迹图，右为 X 正方向，下为 Y 正方向")
        .allowsHitTesting(false)
    }

    private func grid(_ c: inout GraphicsContext, _ r: CGRect, _ scale: CGFloat) {
        c.fill(Path(r), with: .linearGradient(
            Gradient(colors: [steel.opacity(0.08), steel.opacity(0.025)]),
            startPoint: r.origin, endPoint: CGPoint(x: r.maxX, y: r.maxY)))
        var fine = Path(), bold = Path(), ticks = Path()
        for vertical in [true, false] {
            let span = vertical ? 400 : 240
            for unit in stride(from: 0, through: span, by: 20) {
                let major = unit.isMultiple(of: 100)
                let offset = CGFloat(unit) * scale
                let extent = vertical ? r.height : r.width
                func at(_ v: CGFloat) -> CGPoint {
                    CGPoint(x: r.minX + (vertical ? offset : v), y: r.minY + (vertical ? v : offset))
                }
                if unit > 0 && unit < span {
                    if major { bold.move(to: at(0)); bold.addLine(to: at(extent)) }
                    else { fine.move(to: at(0)); fine.addLine(to: at(extent)) }
                }
                let length: CGFloat = major ? 3.5 : 1.5
                ticks.move(to: at(-length)); ticks.addLine(to: at(0))
                ticks.move(to: at(extent)); ticks.addLine(to: at(extent + length))
            }
        }
        c.stroke(fine, with: .color(steel.opacity(0.085)), lineWidth: 0.6)
        c.stroke(bold, with: .color(steel.opacity(0.17)), lineWidth: 0.8)
        c.stroke(Path(r), with: .color(steel.opacity(0.38)), lineWidth: 0.8)
        c.stroke(ticks, with: .color(steel.opacity(0.52)), lineWidth: 0.8)
        func legend(_ text: String, _ x: CGFloat, _ y: CGFloat) {
            let label = Text(verbatim: text).font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(steel.opacity(0.83))
            c.draw(label, at: CGPoint(x: x, y: y))
        }
        legend("+X →", r.midX, r.minY - 10)
        legend("+Y ↓", r.minX / 2, r.midY)
        legend("400 × 240", r.midX, r.maxY + 10)
    }

    private func reticle(_ c: inout GraphicsContext, _ p: CGPoint, _ r: CGRect) {
        var axes = Path()
        axes.move(to: CGPoint(x: r.minX, y: p.y)); axes.addLine(to: CGPoint(x: r.maxX, y: p.y))
        axes.move(to: CGPoint(x: p.x, y: r.minY)); axes.addLine(to: CGPoint(x: p.x, y: r.maxY))
        c.stroke(axes, with: .color(tint.opacity(0.63)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        func disk(_ radius: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2))
        }
        c.fill(disk(17), with: .radialGradient(Gradient(colors: [tint.opacity(0.65), tint.opacity(0)]),
                                               center: p, startRadius: 1, endRadius: 17))
        c.fill(disk(7), with: .color(.black.opacity(0.56)))
        c.stroke(disk(7), with: .color(tint), lineWidth: 1.5)
        c.fill(disk(3.5), with: .color(tint))
        c.fill(disk(1.6), with: .color(.white))
    }
}
