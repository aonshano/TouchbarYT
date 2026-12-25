import Cocoa

let size = CGSize(width: 1024, height: 1024)
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let ctx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = ctx
let cg = ctx.cgContext

// Outer macOS squircle background
let rect = CGRect(x: 64, y: 64, width: 896, height: 896)
let bgPath = NSBezierPath(roundedRect: rect, xRadius: 200, yRadius: 200)
NSColor(calibratedRed: 0.14, green: 0.15, blue: 0.17, alpha: 1.0).setFill()
bgPath.fill()

// Glowing OLED Touch Bar strip across center
let barRect = CGRect(x: 104, y: 422, width: 816, height: 180)
let barPath = NSBezierPath(roundedRect: barRect, xRadius: 36, yRadius: 36)
NSColor.black.setFill()
barPath.fill()
NSColor(calibratedWhite: 0.32, alpha: 1.0).setStroke()
barPath.lineWidth = 6
barPath.stroke()

// Left side: Red YouTube video window inside Touch Bar
let screenRect = CGRect(x: 132, y: 446, width: 290, height: 132)
let screenPath = NSBezierPath(roundedRect: screenRect, xRadius: 22, yRadius: 22)
NSColor(calibratedRed: 0.92, green: 0.16, blue: 0.18, alpha: 1.0).setFill()
screenPath.fill()

// Crisp white Play triangle inside video window
let tri = NSBezierPath()
tri.move(to: CGPoint(x: 254, y: 480))
tri.line(to: CGPoint(x: 254, y: 544))
tri.line(to: CGPoint(x: 312, y: 512))
tri.close()
NSColor.white.setFill()
tri.fill()

// Control Strip divider line
cg.setStrokeColor(NSColor(calibratedWhite: 0.25, alpha: 1.0).cgColor)
cg.setLineWidth(4)
cg.move(to: CGPoint(x: 444, y: 446))
cg.addLine(to: CGPoint(x: 444, y: 578))
cg.strokePath()

// Right side: 4 Control Strip pills (Brightness, Volume, Mute, Siri)
let pillWidth: CGFloat = 100
let pillHeight: CGFloat = 116
let startX: CGFloat = 464
let pillY: CGFloat = 454
let gap: CGFloat = 12

for i in 0..<4 {
    let px = startX + CGFloat(i) * (pillWidth + gap)
    let pillRect = CGRect(x: px, y: pillY, width: pillWidth, height: pillHeight)
    let pillPath = NSBezierPath(roundedRect: pillRect, xRadius: 20, yRadius: 20)
    NSColor(calibratedWhite: 0.18, alpha: 1.0).setFill()
    pillPath.fill()

    let cx = px + pillWidth / 2
    let cy = pillY + pillHeight / 2

    if i == 0 {
        // 1. Brightness Sun icon
        NSColor.white.setStroke()
        cg.setLineWidth(5)
        let sun = NSBezierPath(ovalIn: CGRect(x: cx - 12, y: cy - 12, width: 24, height: 24))
        sun.lineWidth = 5
        sun.stroke()
        for a in 0..<8 {
            let angle = CGFloat(a) * .pi / 4
            cg.move(to: CGPoint(x: cx + cos(angle) * 19, y: cy + sin(angle) * 19))
            cg.addLine(to: CGPoint(x: cx + cos(angle) * 28, y: cy + sin(angle) * 28))
        }
        cg.strokePath()
    } else if i == 1 {
        // 2. Volume Speaker + Sound Waves
        NSColor.white.setFill()
        let spk = NSBezierPath()
        spk.move(to: CGPoint(x: cx - 22, y: cy - 8))
        spk.line(to: CGPoint(x: cx - 10, y: cy - 8))
        spk.line(to: CGPoint(x: cx + 2, y: cy - 20))
        spk.line(to: CGPoint(x: cx + 2, y: cy + 20))
        spk.line(to: CGPoint(x: cx - 10, y: cy + 8))
        spk.line(to: CGPoint(x: cx - 22, y: cy + 8))
        spk.close()
        spk.fill()

        NSColor.white.setStroke()
        let wave1 = NSBezierPath()
        wave1.appendArc(withCenter: CGPoint(x: cx + 4, y: cy), radius: 11, startAngle: -45, endAngle: 45)
        wave1.lineWidth = 4.5
        wave1.stroke()

        let wave2 = NSBezierPath()
        wave2.appendArc(withCenter: CGPoint(x: cx + 4, y: cy), radius: 20, startAngle: -45, endAngle: 45)
        wave2.lineWidth = 4.5
        wave2.stroke()
    } else if i == 2 {
        // 3. Mute Speaker + Slash
        NSColor.white.setFill()
        let spk = NSBezierPath()
        spk.move(to: CGPoint(x: cx - 20, y: cy - 8))
        spk.line(to: CGPoint(x: cx - 8, y: cy - 8))
        spk.line(to: CGPoint(x: cx + 4, y: cy - 20))
        spk.line(to: CGPoint(x: cx + 4, y: cy + 20))
        spk.line(to: CGPoint(x: cx - 8, y: cy + 8))
        spk.line(to: CGPoint(x: cx - 20, y: cy + 8))
        spk.close()
        spk.fill()

        NSColor(calibratedRed: 0.95, green: 0.25, blue: 0.25, alpha: 1.0).setStroke()
        cg.setLineWidth(5)
        cg.move(to: CGPoint(x: cx + 11, y: cy - 10))
        cg.addLine(to: CGPoint(x: cx + 25, y: cy + 10))
        cg.move(to: CGPoint(x: cx + 25, y: cy - 10))
        cg.addLine(to: CGPoint(x: cx + 11, y: cy + 10))
        cg.strokePath()
    } else if i == 3 {
        // 4. Siri glowing orb
        let siriColors: [(NSColor, CGFloat)] = [
            (NSColor(calibratedRed: 0.15, green: 0.75, blue: 0.95, alpha: 0.85), 26),
            (NSColor(calibratedRed: 0.85, green: 0.25, blue: 0.75, alpha: 0.80), 21),
            (NSColor(calibratedRed: 0.30, green: 0.90, blue: 0.65, alpha: 0.85), 15)
        ]
        for (col, r) in siriColors {
            col.setFill()
            NSBezierPath(ovalIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)).fill()
        }
    }
}

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "/tmp/icon_1024.png"))
