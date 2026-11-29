import AppKit
import Foundation

let output = CommandLine.arguments[1]
let size = 1024
let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()
let rect = NSRect(x: 0, y: 0, width: size, height: size)

let bg = NSGradient(colors: [
    NSColor(calibratedRed: 0.015, green: 0.012, blue: 0.025, alpha: 1),
    NSColor(calibratedRed: 0.12, green: 0.005, blue: 0.018, alpha: 1)
])!
bg.draw(in: rect, angle: -90)

let glow = NSBezierPath(ovalIn: NSRect(x: 105, y: 110, width: 814, height: 814))
NSColor(calibratedRed: 0.95, green: 0.015, blue: 0.035, alpha: 0.13).setFill()
glow.fill()

let buttonRect = NSRect(x: 150, y: 235, width: 724, height: 520)
let button = NSBezierPath(roundedRect: buttonRect, xRadius: 145, yRadius: 145)
NSGradient(colors: [
    NSColor(calibratedRed: 1.0, green: 0.12, blue: 0.15, alpha: 1),
    NSColor(calibratedRed: 0.55, green: 0.0, blue: 0.025, alpha: 1)
])!.draw(in: button, angle: -90)
NSColor(calibratedRed: 1, green: 0.22, blue: 0.25, alpha: 1).setStroke()
button.lineWidth = 13
button.stroke()

let triangle = NSBezierPath()
triangle.move(to: NSPoint(x: 425, y: 370))
triangle.line(to: NSPoint(x: 425, y: 620))
triangle.line(to: NSPoint(x: 650, y: 495))
triangle.close()
NSColor.white.setFill()
triangle.fill()

let crown = NSBezierPath()
crown.move(to: NSPoint(x: 300, y: 790))
crown.line(to: NSPoint(x: 260, y: 900))
crown.line(to: NSPoint(x: 420, y: 845))
crown.line(to: NSPoint(x: 512, y: 960))
crown.line(to: NSPoint(x: 604, y: 845))
crown.line(to: NSPoint(x: 764, y: 900))
crown.line(to: NSPoint(x: 724, y: 790))
crown.close()
NSColor.white.setFill()
crown.fill()

for x in [260.0, 512.0, 764.0] {
    let centerX = CGFloat(x)
    let centerY: CGFloat = x == 512 ? 954 : 899
    NSBezierPath(ovalIn: NSRect(x: centerX - 24, y: centerY - 24, width: 48, height: 48)).fill()
}

image.unlockFocus()
guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let data = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Could not render app icon")
}
try data.write(to: URL(fileURLWithPath: output))
