import AppKit
import WebKit

// Custom WKWebView subclass ensuring keyboard focus stays crisp for arcade controls
final class ZonerWebView: WKWebView {
    override var acceptsFirstResponder: Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate, NSWindowDelegate {
    private var window: NSWindow!
    private var webView: ZonerWebView!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        buildMenuBar()
        buildMainWindow()
        loadGame()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    private func buildMainWindow() {
        let initialSize = NSSize(width: 1180, height: 800)
        let style: NSWindow.StyleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]

        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: style,
            backing: .buffered,
            defer: false
        )
        window.title = "ZONER"
        window.minSize = NSSize(width: 820, height: 600)
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(calibratedRed: 0.02, green: 0.03, blue: 0.07, alpha: 1.0)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.collectionBehavior = [.fullScreenPrimary]
        window.delegate = self
        window.center()

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        webView = ZonerWebView(frame: window.contentView!.bounds, configuration: config)
        webView.autoresizingMask = [.width, .height]
        webView.navigationDelegate = self
        webView.setValue(false, forKey: "drawsBackground")

        // Slight top inset under hidden traffic lights if desired, or let HUD clear them cleanly
        window.contentView?.addSubview(webView)
        window.makeKeyAndOrderFront(nil)
    }

    private func loadGame() {
        guard let url = Bundle.main.url(forResource: "ZONER", withExtension: "html") else {
            let alert = NSAlert()
            alert.messageText = "Missing ZONER.html Resource"
            alert.informativeText = "Could not locate ZONER.html inside the application bundle."
            alert.runModal()
            NSApp.terminate(nil)
            return
        }
        webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Add subtle left padding in HUD for macOS window traffic-light buttons
        let js = """
        (function() {
          var hud = document.getElementById('hud');
          if (hud) { hud.style.paddingLeft = '84px'; hud.style.webkitAppRegion = 'drag'; }
          document.querySelectorAll('#hud button').forEach(function(b) { b.style.webkitAppRegion = 'no-drag'; });
        })();
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
        window.makeFirstResponder(webView)
    }

    func windowDidBecomeKey(_ notification: Notification) {
        if let webView = webView {
            window.makeFirstResponder(webView)
        }
    }

    // MARK: - Native macOS Menu Bar
    private func buildMenuBar() {
        let mainMenu = NSMenu()

        // App Menu
        let appItem = NSMenuItem()
        let appMenu = NSMenu(title: "ZONER")
        appMenu.addItem(withTitle: "About ZONER", action: #selector(showAbout), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Hide ZONER", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        let hideOthers = appMenu.addItem(withTitle: "Hide Others", action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h")
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        appMenu.addItem(withTitle: "Show All", action: #selector(NSApplication.unhideAllApplications(_:)), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Quit ZONER", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        mainMenu.addItem(appItem)

        // Game Menu
        let gameItem = NSMenuItem()
        let gameMenu = NSMenu(title: "Game")
        gameMenu.addItem(withTitle: "New Game", action: #selector(menuNewGame), keyEquivalent: "n")
        gameMenu.addItem(withTitle: "Title & Difficulty Select", action: #selector(menuTitleScreen), keyEquivalent: "t")
        gameMenu.addItem(NSMenuItem.separator())
        gameMenu.addItem(withTitle: "Pause / Resume", action: #selector(menuTogglePause), keyEquivalent: "p")
        gameMenu.addItem(NSMenuItem.separator())
        gameMenu.addItem(withTitle: "Toggle Music", action: #selector(menuToggleMusic), keyEquivalent: "m")
        let sfxItem = gameMenu.addItem(withTitle: "Toggle Sound Effects", action: #selector(menuToggleSfx), keyEquivalent: "m")
        sfxItem.keyEquivalentModifierMask = [.command, .shift]
        gameItem.submenu = gameMenu
        mainMenu.addItem(gameItem)

        // View Menu
        let viewItem = NSMenuItem()
        let viewMenu = NSMenu(title: "View")
        let fsItem = viewMenu.addItem(withTitle: "Enter Full Screen", action: #selector(NSWindow.toggleFullScreen(_:)), keyEquivalent: "f")
        fsItem.keyEquivalentModifierMask = [.command, .control]
        viewItem.submenu = viewMenu
        mainMenu.addItem(viewItem)

        // Window Menu
        let winItem = NSMenuItem()
        let winMenu = NSMenu(title: "Window")
        winMenu.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "w")
        winMenu.addItem(withTitle: "Zoom", action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        winItem.submenu = winMenu
        mainMenu.addItem(winItem)

        NSApp.mainMenu = mainMenu
        NSApp.windowsMenu = winMenu
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "ZONER"
        alert.informativeText = "Version 1.0\n\nA modern neon-vector tribute to the 1981 arcade classic Qix, featuring procedural Web Audio synthwave soundscapes and Starter-to-Overdrive difficulty modes."
        alert.alertStyle = .informational
        alert.runModal()
    }

    @objc private func menuNewGame() {
        webView?.evaluateJavaScript("window.ZONER_BRIDGE && window.ZONER_BRIDGE.newGame()", completionHandler: nil)
    }

    @objc private func menuTitleScreen() {
        webView?.evaluateJavaScript("window.ZONER_BRIDGE && window.ZONER_BRIDGE.showTitleMenu()", completionHandler: nil)
    }

    @objc private func menuTogglePause() {
        webView?.evaluateJavaScript("window.ZONER_BRIDGE && window.ZONER_BRIDGE.togglePause()", completionHandler: nil)
    }

    @objc private func menuToggleMusic() {
        webView?.evaluateJavaScript("window.ZONER_BRIDGE && window.ZONER_BRIDGE.toggleMusic()", completionHandler: nil)
    }

    @objc private func menuToggleSfx() {
        webView?.evaluateJavaScript("window.ZONER_BRIDGE && window.ZONER_BRIDGE.toggleSfx()", completionHandler: nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
