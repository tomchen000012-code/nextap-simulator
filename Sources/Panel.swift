import AppKit
import SwiftUI

enum Section: String, CaseIterable {
    case motion = "坐标轨迹", fit = "四点拟合", task = "任务预演"
}

final class PanelModel: ObservableObject {
    @Published var motion = Motion()
    @Published var section = Section.motion {
        didSet { motion.stop() }
    }
    var dialVector: Stick? { motion.vector }
    func drag(x: Double, y: Double) {
        guard section == .motion, NSApp.isActive,
              let stick = Stick.dial(x, y) else { release(.dial); return }
        let slow = NSApp.currentEvent?.modifierFlags.contains(.shift) == true
        motion.start(.dial, stick, fine: slow)
    }
    func release(_ input: Input) { motion.release(input) }
}

struct Panel: View {
    @ObservedObject var model: PanelModel
    private var m: Motion { model.motion }
    private var accent: Color { m.paused ? .amberPad : m.fine ? .skyPad : .mintPad }
    private var state: String {
        if m.paused { return "已暂停" }
        if m.fine { return "精细移动" }
        return m.vector == nil ? "等待输入" : "移动中"
    }
    private func control(_ label: String, _ symbol: String, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            Label(label, systemImage: symbol).frame(minWidth: 84)
        }.controlSize(.large)
    }
    private var controls: some View {
        HStack(spacing: 22) {
            VStack(spacing: 19) {
                Options(items: ["手柄", "直控"], index: Binding(
                    get: { m.direct ? 1 : 0 }, set: { model.motion.direct = $0 == 1 }
                )).frame(width: 212)
                .onChange(of: m.direct) { _, _ in model.motion.stop() }
                Dial(model: model, tint: accent)
                    .opacity(m.paused ? 0.55 : 1)
                    .allowsHitTesting(!m.paused)
                Text(m.direct ? "直控 · 按住连续移动" : "手柄 · 短按一步，长按连续移动")
                    .font(.callout).foregroundStyle(Color.dimPad)
            }.frame(width: 320)
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label(state, systemImage: m.paused ? "pause.circle.fill" : "dot.scope")
                        .foregroundStyle(accent)
                    Spacer()
                    Text(String(format: "X %6.1f    Y %6.1f", m.point.x, m.point.y))
                        .font(.system(size: 16, weight: .semibold, design: .monospaced))
                }
                Stage(point: m.point, trail: m.trail, tint: accent)
                HStack(spacing: 14) {
                    Picker("步长", selection: $model.motion.step) {
                        ForEach([1, 4, 8, 16], id: \.self) { n in Text(String(n)).tag(n) }
                    }.frame(width: 125).disabled(m.direct)
                    Spacer()
                    Text("速度")
                    Slider(value: $model.motion.speed, in: 24...144, step: 12)
                        .accessibilityLabel("虚拟速度").frame(width: 178)
                    Text(String(format: "%.0f 格/秒", m.fine ? 12 : m.speed))
                        .monospacedDigit().frame(width: 78, alignment: .trailing)
                }
                HStack(spacing: 12) {
                    control(m.paused ? "继续练习" : "暂停", m.paused ? "play.fill" : "pause.fill") {
                        model.motion.togglePause()
                    }.buttonStyle(.borderedProminent)
                    control("回到中心", "scope") { model.motion.reset() }
                    control("清空轨迹", "eraser") { model.motion.clear() }
                }
            }.padding(.vertical, 12)
        }.padding(.horizontal, 18)
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "gamecontroller.fill").font(.title).foregroundStyle(Color.mintPad)
                Text("NexTap").font(.system(size: 23, weight: .bold, design: .rounded))
                Text("离线模拟手柄").font(.title3).foregroundStyle(Color.dimPad)
                Spacer()
                Options(items: Section.allCases.map(\.rawValue), index: Binding(
                    get: { Section.allCases.firstIndex(of: model.section) ?? 0 },
                    set: { model.section = Section.allCases[$0] }
                )).frame(width: 340)
            }
            Group {
                if model.section == .motion { controls }
                else { Lab(task: model.section == .task) }
            }
            .frame(width: 930, height: 430)
            .background(Color(hex: 0x141f2d), in: RoundedRectangle(cornerRadius: 18))
            HStack(spacing: 7) {
                Image(systemName: "info.circle")
                Text(model.section == .motion
                    ? "拖动摇杆或用方向键 / WASD · 按住 Shift 再移动可精调 · 空格暂停或继续 · Esc 暂停"
                    : "本页仅使用虚构坐标，切换页面时停止摇杆输入。")
                Spacer()
                Text("仅屏幕模拟").foregroundStyle(Color.mintPad)
            }.font(.callout).foregroundStyle(Color.dimPad)
        }
        .padding(24).background(Color.inkPad).foregroundStyle(.white)
        .tint(Color.mintPad).preferredColorScheme(.dark)
    }
}
