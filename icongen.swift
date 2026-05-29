// icongen — extract a macOS application's real icon to a PNG of an EXACT size.
// Usage: icongen <app-name-or-bundle-path> <output-png-path> [size]
//
// Resolves an app NAME to its bundle path via NSWorkspace (running apps first),
// so NO AppleScript/osascript is needed — that means NO Automation (TCC)
// permission prompts. Handles .icns and Assets.car asset-catalog icons alike,
// and renders into a fixed-size bitmap so output is exactly <size>x<size> px.
import Cocoa

let args = CommandLine.arguments
guard args.count >= 3 else {
    FileHandle.standardError.write("usage: icongen <app-name-or-path> <out.png> [size]\n".data(using: .utf8)!)
    exit(1)
}

let target = args[1]
let outPath = args[2]
let size = args.count >= 4 ? (Int(args[3]) ?? 128) : 128

func resolveAppPath(_ s: String) -> String? {
    let fm = FileManager.default
    // Already a bundle path?
    if s.hasSuffix(".app"), fm.fileExists(atPath: s) {
        return s
    }
    let name = s.trimmingCharacters(in: .whitespacesAndNewlines)
    // Match a running application by localized name (no TCC, no AppleScript).
    // Every windowed app is a running app, so this covers all real cases.
    for app in NSWorkspace.shared.runningApplications {
        if app.localizedName == name, let url = app.bundleURL {
            return url.path
        }
    }
    return nil
}

guard let appPath = resolveAppPath(target) else { exit(2) }

let src = NSWorkspace.shared.icon(forFile: appPath)

guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                 pixelsWide: size, pixelsHigh: size,
                                 bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                 isPlanar: false, colorSpaceName: .deviceRGB,
                                 bytesPerRow: 0, bitsPerPixel: 0) else {
    exit(1)
}
rep.size = NSSize(width: size, height: size)

guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else { exit(1) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = ctx
src.draw(in: NSRect(x: 0, y: 0, width: size, height: size),
         from: .zero, operation: .copy, fraction: 1.0)
NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
do {
    try png.write(to: URL(fileURLWithPath: outPath))
} catch {
    exit(1)
}
