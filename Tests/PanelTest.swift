import SwiftUI

@main
struct PanelTest {
    @MainActor static func main() {
        let model = PanelModel()
        for tab in [Section.fit, .task] {
            model.section = .motion
            model.motion.start(.key(0), .arrow(.left))
            precondition(model.dialVector != nil)
            model.section = tab
            let point = model.motion.point
            model.motion.tick(0.05)
            precondition(model.motion.point == point && model.dialVector == nil)
        }
        print("页面切换停止输入测试通过")
    }
}
