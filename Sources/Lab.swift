import SwiftUI

// 所有点均在虚构的单位正方形内。原点在左上角。
enum LabMath {
    static let anchors = [CGPoint(x: 0.16, y: 0.19), CGPoint(x: 0.76, y: 0.13),
                          CGPoint(x: 0.20, y: 0.80)]

    // 输入的三个基准点依次为 (0,0)、(1,0)、(0,1)，第四点不参与拟合。
    static func predict(_ u: CGFloat, _ v: CGFloat) -> CGPoint {
        let a = anchors[0], b = anchors[1], c = anchors[2]
        return CGPoint(x: a.x + u * (b.x - a.x) + v * (c.x - a.x),
                       y: a.y + u * (b.y - a.y) + v * (c.y - a.y))
    }

    static let targets = [CGPoint(x: 0.49, y: 0.19), CGPoint(x: 0.83, y: 0.32),
                          CGPoint(x: 0.63, y: 0.73), CGPoint(x: 0.28, y: 0.81)]
    static let start = CGPoint(x: 0.12, y: 0.5)

    static func route(to point: CGPoint) -> [CGPoint] {
        let mid = (point.x + start.x) / 2
        return [start, CGPoint(x: mid, y: start.y), CGPoint(x: mid, y: point.y), point]
    }

    static func length(_ points: [CGPoint]) -> CGFloat {
        zip(points, points.dropFirst()).reduce(0) { sum, pair in
            sum + hypot(pair.0.x - pair.1.x, pair.0.y - pair.1.y)
        }
    }
}

struct Lab: View {
    let task: Bool
    @State private var dx: CGFloat = 0.06
    @State private var dy: CGFloat = -0.04
    @State private var choice = 0
    @State private var preview = false
    private let mint = Color(red: 0.34, green: 0.89, blue: 0.78)
    private let steel = Color(red: 0.66, green: 0.74, blue: 0.83)
    private let names = ["圆形", "方形", "三角形", "菱形"]
    private let icons = ["circle.fill", "square.fill", "triangle.fill", "diamond.fill"]
    private var fourth: CGPoint { LabMath.predict(1, 1) }
    private var testPoint: CGPoint { CGPoint(x: fourth.x + dx, y: fourth.y + dy) }
    private var target: CGPoint { LabMath.targets[choice] }
    private var route: [CGPoint] { LabMath.route(to: target) }

    private func pair(_ p: CGPoint) -> String {
        String(format: "(%.2f, %.2f)", p.x, p.y)
    }

    private var plot: some View {
        Canvas { c, size in
            let side = min(size.width - 60, size.height - 64)
            let box = CGRect(x: (size.width - side) / 2, y: (size.height - side) / 2,
                             width: side, height: side)
            func pixel(_ p: CGPoint) -> CGPoint {
                CGPoint(x: box.minX + p.x * box.width, y: box.minY + p.y * box.height)
            }
            func line(_ points: [CGPoint], _ color: Color, _ width: CGFloat = 2) {
                var path = Path()
                path.addLines(points.map(pixel))
                c.stroke(path, with: .color(color), lineWidth: width)
            }
            func mark(_ p: CGPoint, _ symbol: String, _ label: String, _ color: Color) {
                let q = pixel(p)
                let icon = Image(systemName: symbol).renderingMode(.template)
                var resolved = c.resolve(icon)
                resolved.shading = .color(color)
                c.draw(resolved, in: CGRect(x: q.x - 8, y: q.y - 8, width: 16, height: 16))
                if !label.isEmpty {
                    let text = Text(label).font(.system(size: 12, weight: .medium)).foregroundColor(color)
                    c.draw(text, at: CGPoint(x: q.x, y: q.y + (p.y < 0.5 ? -21 : 21)))
                }
            }
            for i in 0...10 {
                let t = CGFloat(i) / 10
                line([CGPoint(x: t, y: 0), CGPoint(x: t, y: 1)], steel.opacity(0.18), 1)
                line([CGPoint(x: 0, y: t), CGPoint(x: 1, y: t)], steel.opacity(0.18), 1)
            }
            if task {
                if preview { line(route, mint) }
                mark(LabMath.start, "circle", "起点", .white)
                for (i, p) in LabMath.targets.enumerated() {
                    mark(p, icons[i], names[i], choice == i ? mint : steel)
                }
            } else {
                let a = LabMath.anchors
                line([a[0], a[1], fourth, a[2], a[0]], mint.opacity(0.7))
                for (i, p) in a.enumerated() { mark(p, "circle.fill", "点 \(i + 1)", mint) }
                line([fourth, testPoint], .orange)
                mark(fourth, "plus", "", .white)
                mark(testPoint, "circle", "点 4", .orange)
            }
        }
        .background(Color.black.opacity(0.26), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityHidden(true)
    }

    private func row(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).foregroundStyle(steel)
            Spacer()
            Text(value).monospacedDigit().bold()
        }
    }

    @ViewBuilder private var fitControls: some View {
        Text("用前三点确定平面变换。移动橙色的第四点，观察它与白色十字预测点的距离。")
            .foregroundStyle(steel).fixedSize(horizontal: false, vertical: true)
        row("水平偏移", String(format: "%+.2f", dx))
        Slider(value: $dx, in: -0.12...0.12, step: 0.01).accessibilityLabel("水平偏移")
        row("垂直偏移", String(format: "%+.2f", dy))
        Slider(value: $dy, in: -0.12...0.12, step: 0.01).accessibilityLabel("垂直偏移")
        Divider()
        row("预测位置", pair(fourth))
        row("第四点位置", pair(testPoint))
        row("检验误差", String(format: "%.4f", LabMath.length([fourth, testPoint])))
        Button("偏移归零") { dx = 0; dy = 0 }
    }

    @ViewBuilder private var taskControls: some View {
        Text("选择一个图形，预演从起点到目标的三段折线。所有数值均由图中的虚构坐标计算。")
            .foregroundStyle(steel).fixedSize(horizontal: false, vertical: true)
        Options(items: names, index: $choice)
            .accessibilityLabel("目标图形")
            .onChange(of: choice) { _, _ in preview = false }
        row("起点", pair(LabMath.start))
        row("目标", pair(target))
        Divider()
        row("第一次转向", preview ? pair(route[1]) : "待预演")
        row("第二次转向", preview ? pair(route[2]) : "待预演")
        row("路线总长", preview ? String(format: "%.3f", LabMath.length(route)) : "待预演")
        Button(preview ? "清除路线" : "预演路线") { preview.toggle() }
    }

    var body: some View {
        HStack(spacing: 28) {
            plot
            VStack(alignment: .leading, spacing: 11) {
                Text(task ? "任务预演" : "四点拟合").font(.title2.bold())
                if task { taskControls } else { fitControls }
                Text("单位坐标 · 向右为正横轴，向下为正纵轴")
                    .font(.caption).foregroundStyle(steel)
            }
            .frame(width: 326)
        }
        .padding(20)
        .foregroundStyle(.white).tint(mint)
        .buttonStyle(.bordered).controlSize(.regular)
    }
}

/// A compact, keyboard-focusable selector for every exercise.
struct Options: View {
    let items: [String]
    @Binding var index: Int
    var body: some View {
        HStack(spacing: 3) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    index = i
                } label: {
                    Text(items[i])
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .foregroundStyle(index == i ? Color.black : Color.white.opacity(0.8))
                        .background(index == i ? Color(red: 0.34, green: 0.89, blue: 0.78) : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(index == i ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
    }
}
