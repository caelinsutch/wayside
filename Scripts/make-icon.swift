// Draws the Wayside app icon. Run: swift Scripts/make-icon.swift
import AppKit

let size = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(
    data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
)!

func color(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: 1
    )
}

// Origin is bottom-left. A deep green enamel sign.
context.setFillColor(color(0x0E4A36))
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

let cream = color(0xF6F1E4)

// Arrow pointing right, upper half.
context.setStrokeColor(cream)
context.setLineWidth(112)
context.setLineCap(.butt)
context.setLineJoin(.miter)
let arrowY: CGFloat = 664
context.move(to: CGPoint(x: 176, y: arrowY))
context.addLine(to: CGPoint(x: 770, y: arrowY))
context.strokePath()
context.move(to: CGPoint(x: 610, y: arrowY + 190))
context.addLine(to: CGPoint(x: 800, y: arrowY))
context.addLine(to: CGPoint(x: 610, y: arrowY - 190))
context.strokePath()

// Rule.
context.setFillColor(cream)
context.fill(CGRect(x: 176, y: 392, width: 672, height: 22))

// One long route "pill" and a dot, so it does not read as three bullets.
context.setFillColor(color(0xFF8A1F))
context.addPath(CGPath(roundedRect: CGRect(x: 176, y: 176, width: 420, height: 150), cornerWidth: 75, cornerHeight: 75, transform: nil))
context.fillPath()
context.setFillColor(cream)
context.fillEllipse(in: CGRect(x: 698, y: 176, width: 150, height: 150))

let image = context.makeImage()!
let rep = NSBitmapImageRep(cgImage: image)
let url = URL(fileURLWithPath: "Wayside/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
try rep.representation(using: .png, properties: [:])!.write(to: url)
print("Wrote \(url.path)")
