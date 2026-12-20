// Overlays a DEBUG banner on the store icon and writes the debug launcher
// assets. Run from the repo root after render_brand_icons.swift:
//   swift scripts/render_debug_icons.swift
import AppKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let branding = root.appendingPathComponent("assets/branding")
let master = branding.appendingPathComponent("icon.png")
guard let source = NSImage(contentsOf: master) else {
  fatalError("Cannot read \(master.path). Run swift scripts/render_brand_icons.swift first.")
}

func drawDebugIcon(size: Int, source: NSImage) -> NSBitmapImageRep {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSColor.clear.setFill()
  NSRect(x: 0, y: 0, width: size, height: size).fill()
  source.draw(in: NSRect(x: 0, y: 0, width: size, height: size))

  // Bottom bar so the mark stays readable on the home screen and in the dock.
  let barHeight = CGFloat(size) * 0.22
  NSColor(calibratedRed: 0.09, green: 0.13, blue: 0.11, alpha: 0.92).setFill()
  NSBezierPath(rect: NSRect(x: 0, y: 0, width: CGFloat(size), height: barHeight)).fill()

  let label = "DEBUG" as NSString
  let fontSize = max(CGFloat(size) * 0.13, 8)
  let font = NSFont.systemFont(ofSize: fontSize, weight: .heavy)
  let attrs: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor(calibratedRed: 0.89, green: 0.71, blue: 0.36, alpha: 1),
  ]
  let textSize = label.size(withAttributes: attrs)
  label.draw(
    at: NSPoint(
      x: (CGFloat(size) - textSize.width) / 2,
      y: (barHeight - textSize.height) / 2),
    withAttributes: attrs)
  NSGraphicsContext.current = nil
  return rep
}

func writePNG(_ rep: NSBitmapImageRep, to url: URL) throws {
  try FileManager.default.createDirectory(
    at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
  try rep.representation(using: .png, properties: [:])!.write(to: url)
  print("Wrote \(url.path.replacingOccurrences(of: root.path + "/", with: ""))")
}

let masterDebug = drawDebugIcon(size: 1024, source: source)
try writePNG(masterDebug, to: branding.appendingPathComponent("icon_debug.png"))

let androidMipmap: [(String, Int)] = [
  ("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192),
]
let androidAdaptive: [(String, Int)] = [
  ("mdpi", 108), ("hdpi", 162), ("xhdpi", 216), ("xxhdpi", 324), ("xxxhdpi", 432),
]

guard let foreground = NSImage(contentsOf: branding.appendingPathComponent("icon_foreground.png")),
      let background = NSImage(contentsOf: branding.appendingPathComponent("icon_background.png")),
      let monochrome = NSImage(contentsOf: branding.appendingPathComponent("icon_monochrome.png"))
else {
  fatalError("Missing adaptive icon layers in assets/branding/")
}

func resized(_ image: NSImage, size: Int) -> NSBitmapImageRep {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSColor.clear.setFill()
  NSRect(x: 0, y: 0, width: size, height: size).fill()
  image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
  NSGraphicsContext.current = nil
  return rep
}

let debugImage = NSImage(size: NSSize(width: 1024, height: 1024))
debugImage.addRepresentation(masterDebug)

for sourceSet in ["debug"] {
  let res = root.appendingPathComponent("android/app/src/\(sourceSet)/res")
  for (density, size) in androidMipmap {
    try writePNG(
      drawDebugIcon(size: size, source: source),
      to: res.appendingPathComponent("mipmap-\(density)/ic_launcher.png"))
  }
  for (density, size) in androidAdaptive {
    try writePNG(
      drawDebugIcon(size: size, source: foreground),
      to: res.appendingPathComponent("drawable-\(density)/ic_launcher_foreground.png"))
    try writePNG(
      resized(background, size: size),
      to: res.appendingPathComponent("drawable-\(density)/ic_launcher_background.png"))
    try writePNG(
      drawDebugIcon(size: size, source: monochrome),
      to: res.appendingPathComponent("drawable-\(density)/ic_launcher_monochrome.png"))
  }
}

func writeAppIconSet(at catalog: URL, idiom: String) throws {
  let set = catalog.appendingPathComponent("AppIconDebug.appiconset")
  try writePNG(masterDebug, to: set.appendingPathComponent("icon_debug.png"))
  let contents: String
  if idiom == "mac" {
    contents = """
    {
      "images" : [
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "1x", "size" : "16x16" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "2x", "size" : "16x16" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "1x", "size" : "32x32" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "2x", "size" : "32x32" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "1x", "size" : "128x128" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "2x", "size" : "128x128" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "1x", "size" : "256x256" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "2x", "size" : "256x256" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "1x", "size" : "512x512" },
        { "filename" : "icon_debug.png", "idiom" : "mac", "scale" : "2x", "size" : "512x512" }
      ],
      "info" : { "author" : "xcode", "version" : 1 }
    }

    """
  } else {
    contents = """
    {
      "images" : [
        {
          "filename" : "icon_debug.png",
          "idiom" : "universal",
          "platform" : "ios",
          "size" : "1024x1024"
        }
      ],
      "info" : { "author" : "xcode", "version" : 1 }
    }

    """
  }
  try contents.write(to: set.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
  let catalogContents = """
  {
    "info" : { "author" : "xcode", "version" : 1 }
  }

  """
  try catalogContents.write(
    to: catalog.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
  print("Wrote \(set.path.replacingOccurrences(of: root.path + "/", with: ""))")
}

try writeAppIconSet(
  at: root.appendingPathComponent("ios/Runner/Assets.xcassets"), idiom: "ios")
try writeAppIconSet(
  at: root.appendingPathComponent("macos/Runner/Assets.xcassets"), idiom: "mac")
