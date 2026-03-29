import SwiftUI
import AppKit

@main
struct MacFunApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let effectManager = EffectManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "sparkles", accessibilityDescription: "MacFun")
        }

        setupMenu()
    }

    private func setupMenu() {
        let menu = NSMenu()

        let header = NSMenuItem(title: "MacFun", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(NSMenuItem.separator())

        for effect in FunEffect.allCases {
            let item = NSMenuItem(
                title: "\(effect.icon)  \(effect.displayName)",
                action: #selector(triggerEffect(_:)),
                keyEquivalent: effect.shortcut
            )
            item.target = self
            item.representedObject = effect
            menu.addItem(item)
        }

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit MacFun", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func triggerEffect(_ sender: NSMenuItem) {
        guard let effect = sender.representedObject as? FunEffect else { return }
        effectManager.play(effect)
    }
}
