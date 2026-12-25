import Cocoa
import AVKit
import AVFoundation

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSTouchBarDelegate {
    var playerWin: NSWindow?
    var promptWin: NSWindow?
    var urlField: NSTextField?
    var statusLabel: NSTextField?
    var winPauseBtn: NSButton?
    var tbPauseBtn: NSButton?
    var player: AVPlayer?
    var currentTitle = "Playing on Touch Bar"

    let vidID = NSTouchBarItem.Identifier("com.aons.vid")
    let pauseID = NSTouchBarItem.Identifier("com.aons.pause")
    let newID = NSTouchBarItem.Identifier("com.aons.new")
    let quitID = NSTouchBarItem.Identifier("com.aons.quit")

    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.setActivationPolicy(.regular)
        let m = NSMenu(); let ei = NSMenuItem(); m.addItem(ei)
        let em = NSMenu(title: "Edit")
        em.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        em.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        ei.submenu = em; NSApp.mainMenu = m
        showPrompt()
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }
    func windowWillClose(_ n: Notification) {
        if let w = n.object as? NSWindow, w == playerWin { player?.pause(); NSApp.terminate(nil) }
    }

    func showPrompt() {
        NSApp.activate(ignoringOtherApps: true)
        if promptWin == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 500, height: 185), styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = "TouchBarYT v1.0.1"; w.center(); w.delegate = self; let c = w.contentView!
            let iconV = NSImageView(frame: NSRect(x: 20, y: 114, width: 52, height: 52))
            iconV.image = NSApp.applicationIconImage; c.addSubview(iconV)
            let titleL = NSTextField(labelWithString: "TouchBarYT")
            titleL.font = NSFont.boldSystemFont(ofSize: 16); titleL.frame = NSRect(x: 84, y: 140, width: 380, height: 22); c.addSubview(titleL)
            let lbl = NSTextField(labelWithString: "Enter a YouTube URL or search query (e.g. Happy Nation Ace of Base):")
            lbl.textColor = .secondaryLabelColor; lbl.frame = NSRect(x: 84, y: 118, width: 400, height: 18); c.addSubview(lbl)

            let f = NSTextField(frame: NSRect(x: 20, y: 78, width: 370, height: 26))
            f.placeholderString = "YouTube URL or search..."; f.usesSingleLineMode = true; f.cell?.isScrollable = true; f.cell?.wraps = false
            self.urlField = f; c.addSubview(f)
            let goBtn = NSButton(frame: NSRect(x: 398, y: 76, width: 82, height: 30))
            goBtn.title = "Play"; goBtn.bezelStyle = .rounded; goBtn.keyEquivalent = "\r"; goBtn.target = self; goBtn.action = #selector(playTyped); c.addSubview(goBtn)
            let clipBtn = NSButton(frame: NSRect(x: 20, y: 20, width: 220, height: 32))
            clipBtn.title = "Paste & Play Directly"; clipBtn.bezelStyle = .rounded; clipBtn.target = self; clipBtn.action = #selector(playClipboard); c.addSubview(clipBtn)
            let infoBtn = NSButton(frame: NSRect(x: 310, y: 20, width: 80, height: 32))
            infoBtn.title = "Info"; infoBtn.bezelStyle = .rounded; infoBtn.target = self; infoBtn.action = #selector(showInfo); c.addSubview(infoBtn)
            let quitBtn = NSButton(frame: NSRect(x: 400, y: 20, width: 80, height: 32))
            quitBtn.title = "Quit"; quitBtn.bezelStyle = .rounded; quitBtn.target = self; quitBtn.action = #selector(quit); c.addSubview(quitBtn)
            self.promptWin = w
        }
        promptWin?.makeKeyAndOrderFront(nil)
        if let f = urlField { promptWin?.makeFirstResponder(f) }
    }
    @objc func playTyped() {
        promptWin?.endEditing(for: nil)
        let raw = (urlField?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return }
        promptWin?.orderOut(nil)
        startYT(raw.hasPrefix("http") ? raw : "ytsearch1:\(raw)")
    }
    @objc func playClipboard() {
        let clip = (NSPasteboard.general.string(forType: .string) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clip.isEmpty else { return }
        promptWin?.orderOut(nil)
        startYT(clip.hasPrefix("http") ? clip : "ytsearch1:\(clip)")
    }
    @objc func showInfo() {
        let a = NSAlert(); a.messageText = "About TouchBarYT (Version 1.0.1)"
        a.informativeText = "Native Universal (Intel + Apple Silicon) macOS app for YouTube playback on the Touch Bar.\n\nCompatible with macOS Catalina (10.15) through Sequoia (15).\n\nCreated by Aon. S in Sweden (Dec 2026)."
        a.addButton(withTitle: "Back"); a.runModal()
    }
    @objc func openNew() { player?.pause(); player = nil; playerWin?.orderOut(nil); showPrompt() }
    func findYtDlp() -> String? {
        ["/opt/homebrew/bin/yt-dlp", "/usr/local/bin/yt-dlp", "/usr/bin/yt-dlp"].first { FileManager.default.fileExists(atPath: $0) }
    }
    func buildPlayerWindow() {
        if playerWin == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 130), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.title = "TouchBarYT v1.0.1"; w.center(); w.delegate = self; let c = w.contentView!
            let iconV = NSImageView(frame: NSRect(x: 20, y: 64, width: 44, height: 44))
            iconV.image = NSApp.applicationIconImage; c.addSubview(iconV)
            let st = NSTextField(labelWithString: "Searching YouTube...")
            st.font = NSFont.boldSystemFont(ofSize: 13); st.lineBreakMode = .byTruncatingTail
            st.frame = NSRect(x: 76, y: 76, width: 304, height: 22); self.statusLabel = st; c.addSubview(st)

            let pBtn = NSButton(frame: NSRect(x: 20, y: 18, width: 110, height: 32))
            pBtn.title = "Pause"; pBtn.bezelStyle = .rounded; pBtn.target = self; pBtn.action = #selector(toggle); self.winPauseBtn = pBtn; c.addSubview(pBtn)
            let nBtn = NSButton(frame: NSRect(x: 140, y: 18, width: 120, height: 32))
            nBtn.title = "New Video"; nBtn.bezelStyle = .rounded; nBtn.target = self; nBtn.action = #selector(openNew); c.addSubview(nBtn)
            let qBtn = NSButton(frame: NSRect(x: 270, y: 18, width: 110, height: 32))
            qBtn.title = "Quit"; qBtn.bezelStyle = .rounded; qBtn.target = self; qBtn.action = #selector(quit); c.addSubview(qBtn)
            self.playerWin = w
        }
        statusLabel?.stringValue = "Searching & loading stream..."; winPauseBtn?.title = "Pause"
        playerWin?.makeKeyAndOrderFront(nil)
    }
    func startYT(_ query: String) {
        guard let ytdlp = findYtDlp() else {
            let a = NSAlert(); a.messageText = "yt-dlp Not Found"
            a.informativeText = "Install yt-dlp and deno first:\nbrew install yt-dlp deno"
            a.runModal(); showPrompt(); return
        }
        buildPlayerWindow()
        DispatchQueue.global().async {
            let p = Process(); p.executableURL = URL(fileURLWithPath: ytdlp)
            p.arguments = ["--no-playlist", "-f", "best[ext=mp4]/18/best", "--print", "title", "-g", query]
            let home = FileManager.default.homeDirectoryForCurrentUser.path
            var env = ProcessInfo.processInfo.environment; env["PATH"] = "\(home)/.deno/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"; p.environment = env
            let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
            let lines = (String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? "").components(separatedBy: .newlines).filter { !$0.isEmpty }
            let stream = lines.first { $0.hasPrefix("http") } ?? ""
            let title = lines.first { !$0.hasPrefix("http") } ?? "Playing on Touch Bar"
            DispatchQueue.main.async {
                if let u = URL(string: stream), !stream.isEmpty {
                    self.currentTitle = title; self.statusLabel?.stringValue = title
                    self.player = AVPlayer(url: u); self.playerWin?.touchBar = self.makeTB(); self.player?.play()
                } else { self.playerWin?.orderOut(nil); self.showPrompt() }
            }
        }
    }
    @objc func toggle() {
        guard let p = player else { return }
        if p.rate == 0 { p.play(); winPauseBtn?.title = "Pause"; tbPauseBtn?.title = "⏸"; statusLabel?.stringValue = currentTitle }
        else { p.pause(); winPauseBtn?.title = "Play"; tbPauseBtn?.title = "▶️"; statusLabel?.stringValue = "Paused — \(currentTitle)" }
    }
    @objc func quit() { player?.pause(); NSApp.terminate(nil) }
    func makeTB() -> NSTouchBar { let tb = NSTouchBar(); tb.delegate = self; tb.defaultItemIdentifiers = [pauseID, vidID, newID, quitID]; return tb }
    func touchBar(_ tb: NSTouchBar, makeItemForIdentifier id: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        if id == pauseID { let i = NSCustomTouchBarItem(identifier: id); let b = NSButton(title: "⏸", target: self, action: #selector(toggle)); self.tbPauseBtn = b; i.view = b; return i }
        if id == newID { let i = NSCustomTouchBarItem(identifier: id); i.view = NSButton(title: "New", target: self, action: #selector(openNew)); return i }
        if id == quitID { let i = NSCustomTouchBarItem(identifier: id); i.view = NSButton(title: "✕", target: self, action: #selector(quit)); return i }
        let i = NSCustomTouchBarItem(identifier: id); let v = NSView(frame: NSRect(x: 0, y: 0, width: 850, height: 30)); v.wantsLayer = true
        if let p = player { let l = AVPlayerLayer(player: p); l.frame = v.bounds; l.videoGravity = .resizeAspect; v.layer?.addSublayer(l) }
        i.view = v; return i
    }
}
let app = NSApplication.shared; let d = AppDelegate(); app.delegate = d; app.run()
