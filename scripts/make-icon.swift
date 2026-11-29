// Draws the TuneTwin app icon: two matching sound waves (a reference and your take) on staff blue.
// Usage: swift scripts/make-icon.swift <output.png> [size]
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
let out = args.count > 1 ? args[1] : "icon.png"
let size = args.count > 2 ? Int(args[2]) ?? 1024 : 1024
let S = CGFloat(size)

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
// noneSkipLast = opaque RGB, no alpha channel (App Store icons must not have alpha).
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

// Background gradient (opaque, full bleed: iOS applies the rounded mask).
let g = CGGradient(colorsSpace: cs, colors: [
    CGColor(red: 0.20, green: 0.40, blue: 0.86, alpha: 1),
    CGColor(red: 0.09, green: 0.20, blue: 0.52, alpha: 1)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: S), end: CGPoint(x: S, y: 0), options: [])

// Faint staff lines.
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.10))
ctx.setLineWidth(S * 0.008)
for i in 0..<5 {
    let y = S * (0.34 + CGFloat(i) * 0.08)
    ctx.move(to: CGPoint(x: S * 0.10, y: y)); ctx.addLine(to: CGPoint(x: S * 0.90, y: y))
}
ctx.strokePath()

func wave(phase: CGFloat, amp: CGFloat, color: CGColor, width: CGFloat) {
    let path = CGMutablePath()
    let x0 = S * 0.16, x1 = S * 0.84, mid = S * 0.5
    let steps = 240
    for k in 0...steps {
        let t = CGFloat(k) / CGFloat(steps)
        let x = x0 + (x1 - x0) * t
        let env = sin(.pi * t)                     // taper at both ends
        let y = mid + amp * S * env * sin(2 * .pi * 2.0 * t + phase)
        k == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
    }
    ctx.addPath(path)
    ctx.setStrokeColor(color); ctx.setLineWidth(width); ctx.setLineCap(.round); ctx.setLineJoin(.round)
    ctx.strokePath()
}
// The reference (soft blue) and your take (white), almost in step: twins.
wave(phase: 0.45, amp: 0.20, color: CGColor(red: 0.66, green: 0.78, blue: 1.0, alpha: 0.95), width: S * 0.055)
wave(phase: 0.0, amp: 0.20, color: CGColor(red: 1, green: 1, blue: 1, alpha: 1), width: S * 0.055)

let img = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, img, nil)
precondition(CGImageDestinationFinalize(dest), "could not write \(out)")
print("wrote \(out) (\(size)px)")
