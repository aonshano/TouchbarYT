    @objc func playTyped() {
        promptWin?.endEditing(for: nil)
        let link = (urlField?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if link.hasPrefix("http") { promptWin?.orderOut(nil); startYT(link) }
    }
    @objc func playClipboard() {
        let clip = (NSPasteboard.general.string(forType: .string) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if clip.hasPrefix("http") { promptWin?.orderOut(nil); startYT(clip) }
    }
    @objc func showInfo() {
        let a = NSAlert(); a.messageText = "About TouchBarYT (Version 1.0.0)"
        a.informativeText = "TouchBarYT turns your MacBook Pro Touch Bar into a native mini-cinema for YouTube videos.\n\nCreated by Aon. S in Sweden (Dec 2026)."
        a.addButton(withTitle: "Back"); a.runModal()
    }
    @objc func openNew() {
        player?.pause(); player = nil; playerWin?.orderOut(nil); showPrompt()
    }
    func buildPlayerWindow() {
        if playerWin == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 380, height: 130), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.title = "TouchBarYT"; w.center(); w.delegate = self; let c = w.contentView!
            let iconV = NSImageView(frame: NSRect(x: 20, y: 64, width: 44, height: 44))
            iconV.image = NSApp.applicationIconImage; c.addSubview(iconV)
            let st = NSTextField(labelWithString: "Loading stream...")
            st.font = NSFont.boldSystemFont(ofSize: 14); st.frame = NSRect(x: 76, y: 76, width: 280, height: 22)
            self.statusLabel = st; c.addSubview(st)

            let pBtn = NSButton(frame: NSRect(x: 20, y: 18, width: 105, height: 32))
            pBtn.title = "Pause"; pBtn.bezelStyle = .rounded; pBtn.target = self; pBtn.action = #selector(toggle); self.winPauseBtn = pBtn; c.addSubview(pBtn)
            let nBtn = NSButton(frame: NSRect(x: 135, y: 18, width: 115, height: 32))
            nBtn.title = "New Video"; nBtn.bezelStyle = .rounded; nBtn.target = self; nBtn.action = #selector(openNew); c.addSubview(nBtn)
            let qBtn = NSButton(frame: NSRect(x: 260, y: 18, width: 100, height: 32))
            qBtn.title = "Quit"; qBtn.bezelStyle = .rounded; qBtn.target = self; qBtn.action = #selector(quit); c.addSubview(qBtn)
            self.playerWin = w
        }
        statusLabel?.stringValue = "Loading stream..."; winPauseBtn?.title = "Pause"
        playerWin?.makeKeyAndOrderFront(nil)
    }
    func startYT(_ urlStr: String) {
        buildPlayerWindow()
        DispatchQueue.global().async {
            let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/local/bin/yt-dlp")
            p.arguments = ["--no-playlist", "-f", "best[ext=mp4]/18/best", "-g", urlStr]
            let home = FileManager.default.homeDirectoryForCurrentUser.path
            var env = ProcessInfo.processInfo.environment; env["PATH"] = "\(home)/.deno/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin"; p.environment = env
            let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
            let out = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.components(separatedBy: .newlines).first { $0.hasPrefix("http") } ?? ""
            DispatchQueue.main.async {
                if let u = URL(string: out) {
                    self.statusLabel?.stringValue = "Playing on Touch Bar"
                    self.player = AVPlayer(url: u); self.playerWin?.touchBar = self.makeTB(); self.player?.play()
                } else { self.playerWin?.orderOut(nil); self.showPrompt() }
            }
        }
    }
    @objc func toggle() {
        guard let p = player else { return }
        if p.rate == 0 { p.play(); winPauseBtn?.title = "Pause"; tbPauseBtn?.title = "⏸"; statusLabel?.stringValue = "Playing on Touch Bar" }
        else { p.pause(); winPauseBtn?.title = "Play"; tbPauseBtn?.title = "▶️"; statusLabel?.stringValue = "Paused" }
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
