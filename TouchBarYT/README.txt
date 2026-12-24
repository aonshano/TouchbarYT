TouchBarYT (Version 1.0.0)
============================

Turn your MacBook Pro's 2170x60 OLED Touch Bar into a native mini-cinema for YouTube videos.
Built natively in Swift using AppKit (NSTouchBar) and AVFoundation by Aon. S.

Features
--------
- True 16:9 aspect ratio centered above your keyboard without stretching.
- Native macOS window with URL input, one-click Paste & Play Directly, and a Now Playing control window.
- Touch Bar controls for Pause/Play, switching videos, and quitting.
- Programmatic CoreGraphics Control Strip app icon generator (make_icon.swift).

Requirements
------------
- macOS on a MacBook Pro with a Touch Bar
- yt-dlp and deno (brew install yt-dlp deno)
- Xcode Command Line Tools (only needed if building from source via build.sh)

Option 1: Install from DMG (Recommended)
----------------------------------------
1. Download TouchBarYT-1.0.0.dmg from the GitHub Releases page and open it.
2. Drag TouchBarYT.app into the Applications shortcut folder inside the disk image.
3. First-time launch note (macOS Gatekeeper): Because this open-source build is self-signed, open your Applications folder, Right-Click (or Control-Click) TouchBarYT.app, and choose "Open" the first time you run it.

Option 2: Build from Source
---------------------------
1. Open Terminal in this folder.
2. Run:
   chmod +x build.sh
   ./build.sh
3. Open TouchBarYT from your Applications folder.

License
-------
Dual-licensed under GNU GPL-3.0 and MIT (see LICENSE and LICENSE-MIT.txt).
Copyright (c) 2026 Aon. S. All credit notices must be preserved.
