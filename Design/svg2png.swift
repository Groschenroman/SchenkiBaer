// Renders an SVG to PNG on macOS. usage: svg2png in.svg out.png width [opaque]
// "opaque" leaves out the alpha channel, as app icons require.
import AppKit
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard let image = NSImage(contentsOfFile: args[1]) else { fatalError("cannot read SVG") }
let size = Int(args[3])!
let aspect = image.size.height / image.size.width
let height = Int((CGFloat(size) * aspect).rounded())
let opaque = args.count > 4 && args[4] == "opaque"
let context = CGContext(data: nil, width: size, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: opaque ? CGImageAlphaInfo.noneSkipLast.rawValue : CGImageAlphaInfo.premultipliedLast.rawValue)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
image.draw(in: NSRect(x: 0, y: 0, width: size, height: height))
NSGraphicsContext.restoreGraphicsState()
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
