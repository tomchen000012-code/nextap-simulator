import AppKit
import SwiftUI

@main
struct Launcher {
    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = DemoDelegate()
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class DemoDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let model = PanelModel()
    var window: NSWindow!
    private var monitor: Any?
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let item = NSMenuItem()
        let submenu = NSMenu()
        submenu.addItem(withTitle: "隐藏模拟手柄", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        submenu.addItem(withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        submenu.addItem(withTitle: "退出模拟手柄", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.submenu = submenu
        menu.addItem(item)
        NSApp.mainMenu = menu

        let host = NSHostingController(rootView: Panel(model: model))
        window = NSWindow(contentViewController: host)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.title = "NexTap 离线模拟手柄"
        window.appearance = NSAppearance(named: .darkAqua)
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // Handle only this app's events while its practice window is active.
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.keyDown, .keyUp, .flagsChanged, .leftMouseDown, .rightMouseDown]
        ) { [weak self] event in self?.handle(event) == true ? nil : event }
        var previous = ProcessInfo.processInfo.systemUptime
        let clock = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                let now = ProcessInfo.processInfo.systemUptime
                defer { previous = now }
                guard let self, self.model.motion.vector != nil else { return }
                guard self.window.isKeyWindow, NSApp.isActive,
                      self.model.section == .motion else { self.model.motion.stop(); return }
                self.model.motion.tick(now - previous)
            }
        }
        RunLoop.main.add(clock, forMode: .common)
        timer = clock
    }

    private func handle(_ event: NSEvent) -> Bool {
        guard window.isKeyWindow, NSApp.isActive, model.section == .motion else { return false }
        let code: UInt16
        switch event.type {
        case .keyDown, .keyUp: code = event.keyCode
        case .flagsChanged:
            if model.motion.fine && !event.modifierFlags.contains(.shift) { model.motion.stop() }
            return false
        default:
            model.motion.stop()
            return false
        }
        if event.type == .keyUp {
            let used = model.motion.source == .key(code)
            model.release(.key(code))
            return used
        }
        guard event.modifierFlags.intersection([.command, .control, .option]).isEmpty else {
            model.motion.stop()
            return false
        }
        if code == 49 || code == 53 {
            if !event.isARepeat && (code == 49 || !model.motion.paused) {
                model.motion.togglePause()
            }
            return true
        }
        guard let direction = Direction.fromKey(code) else { return false }
        if !event.isARepeat {
            model.motion.start(.key(code), .arrow(direction), fine: event.modifierFlags.contains(.shift))
        }
        return true
    }

    func applicationDidResignActive(_ notification: Notification) { model.motion.stop() }
    func windowDidResignKey(_ notification: Notification) { model.motion.stop() }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        if let monitor { NSEvent.removeMonitor(monitor) }
    }
}
