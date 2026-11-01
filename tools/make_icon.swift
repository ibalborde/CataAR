import AppKit

// Flattens the transparent emblem onto an opaque background (App Store icons can't carry alpha).
// Usage: swift tools/make_icon.swift design/app-icon-source.png App/Assets.xcassets/AppIcon.appiconset/AppIcon.png
let args = CommandLine.arguments
guard args.count == 3, let source = NSImage(contentsOfFile: args[1]),
  let emblem = source.cgImage(forProposedRect: nil, context: nil, hints: nil)
else { fatalError("usage: make_icon.swift <source.png> <out.png>") }

let size = 1024
let scale = 0.88
let space = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(
  data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space,
  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
else { fatalError("context") }

ctx.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
ctx.interpolationQuality = .high
let side = Double(size) * scale
let origin = (Double(size) - side) / 2
ctx.draw(emblem, in: CGRect(x: origin, y: origin, width: side, height: side))

let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
