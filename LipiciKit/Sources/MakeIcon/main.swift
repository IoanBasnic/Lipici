import AppKit
import LipiciKit
import SwiftUI

// Draws the app icon in all sizes that macOS needs. Usage: make-icon <path to AppIcon.appiconset>

/// The icon with the space and the shadow that macOS icons have around them.
private struct IconTile: View {
    /// Apple's grid: a tile of 824 points in a square of 1024 points.
    private static let tileShare = 824.0 / 1024
    let side: Double

    var body: some View {
        let tile = side * Self.tileShare
        AppIconArt(side: tile)
            .clipShape(.rect(cornerRadius: tile * 0.225))
            .shadow(color: .black.opacity(0.3), radius: side * 0.012, y: side * 0.010)
            .frame(width: side, height: side)
    }
}

@MainActor
private func writeIcon(pixels: Int, to folder: URL) throws {
    let renderer = ImageRenderer(content: IconTile(side: 1024))
    renderer.scale = Double(pixels) / 1024
    guard let image = renderer.cgImage,
          let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    try png.write(to: folder.appending(path: "icon-\(pixels).png"))
}

try MainActor.assumeIsolated {
    guard CommandLine.arguments.count == 2 else {
        print("Usage: make-icon <path to AppIcon.appiconset>")
        exit(1)
    }
    let folder = URL(filePath: CommandLine.arguments[1])
    for pixels in [16, 32, 64, 128, 256, 512, 1024] { try writeIcon(pixels: pixels, to: folder) }

    let images = [16, 32, 128, 256, 512].flatMap { size in
        [1, 2].map { scale in
            #"    { "filename" : "icon-\#(size * scale).png", "idiom" : "mac", "scale" : "\#(scale)x", "size" : "\#(size)x\#(size)" }"#
        }
    }
    let contents = """
    {
      "images" : [
    \(images.joined(separator: ",\n"))
      ],
      "info" : { "author" : "xcode", "version" : 1 }
    }

    """
    try Data(contents.utf8).write(to: folder.appending(path: "Contents.json"))
    print("Icon written to \(folder.path(percentEncoded: false))")
}
