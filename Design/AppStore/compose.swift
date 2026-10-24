// Frames the raw App Store screenshots: a warm espresso background, a caption on top, the screenshot in a
// phone frame, and the bear on some of them. Writes 1320 x 2868 PNGs, the size App Store Connect asks for.
//
// usage: swift Design/AppStore/compose.swift <raw screenshots> <bear art> <output folder>
//   raw screenshots: from the AppStoreScreenshots UI test (de-1-gifts.png, …)
//   bear art: bear.png and birthday.png, rendered from Design/make_bear.py (see README.md here)
import AppKit
import CoreText

let arguments = CommandLine.arguments
let rawFolder = URL(fileURLWithPath: arguments[1])
let artFolder = URL(fileURLWithPath: arguments[2])
let outFolder = URL(fileURLWithPath: arguments[3])

let canvas = CGSize(width: 1320, height: 2868)

struct Caption {
    let title: String
    let subtitle: String
}

/// One App Store image: what's on it, in the order the store shows them.
enum Layout {
    /// One phone with a screenshot, optionally with the bear in front of its lower corner.
    case phone(screenshot: String, bear: Bear?)
    /// Two phones side by side, the first (dark) behind, the second (light) in front.
    case pair(back: String, front: String)
    /// No phone: the bear, large, with the app icon above it.
    case bear
}

enum Bear {
    case holdingPresent, partyHat
}

let pages: [(name: String, layout: Layout, de: Caption, en: Caption)] = [
    ("1-ideas", .phone(screenshot: "1-gifts", bear: .holdingPresent),
     Caption(title: "Alle Geschenkideen\nan einem Ort", subtitle: "Notiert, sobald sie dir einfallen."),
     Caption(title: "All your gift ideas\nin one place", subtitle: "Jot them down the moment they strike.")),
    ("2-status", .phone(screenshot: "3-status", bear: nil),
     Caption(title: "Vom Denken\nzum Schenken", subtitle: "Aktualisiere ganz einfach den Status\neines Geschenks – SchenkiBär fiebert mit."),
     Caption(title: "From thinking\nto giving", subtitle: "Update a gift's status with ease –\nthe bear cheers along.")),
    ("3-details", .phone(screenshot: "2-gift", bear: nil),
     Caption(title: "Alles auf\neinen Blick", subtitle: "Foto, Link, Preis, Anlass – und wer mitschenkt."),
     Caption(title: "Everything\nat a glance", subtitle: "Photo, link, price, occasion – and who chips in.")),
    ("4-birthdays", .phone(screenshot: "4-people", bear: .partyHat),
     Caption(title: "Geburtstage\nim Blick", subtitle: "Steht einer an, setzt der Bär den Partyhut auf."),
     Caption(title: "Never miss\na birthday", subtitle: "When one's coming up, the bear dons its party hat.")),
    ("5-history", .phone(screenshot: "5-person", bear: nil),
     Caption(title: "Wer hat was\nbekommen?", subtitle: "Alle Geschenke pro Person, Jahr für Jahr."),
     Caption(title: "Who got\nwhat?", subtitle: "Every person's gifts, year by year.")),
    ("6-together", .phone(screenshot: "7-together", bear: nil),
     Caption(title: "Gemeinsam\nschenken", subtitle: "Auf einen Blick, wen ihr beschenkt\nund wer zusammen an sie denkt."),
     Caption(title: "Give\ntogether", subtitle: "At a glance: everyone who receives the gift\nand everyone who’s in on it.")),
    ("7-appearance", .pair(back: "1-gifts", front: "6-light"),
     Caption(title: "Hell oder\ndunkel", subtitle: "Ganz wie du magst."),
     Caption(title: "Light\nor dark", subtitle: "Just the way you like it.")),
    ("8-privacy", .bear,
     Caption(title: "Deine Daten\nbleiben bei dir", subtitle: "Kein Konto. Kein Tracking. Keine Tricks.\nUnd auch keine Werbung."),
     Caption(title: "Your data\nstays with you", subtitle: "No account. No tracking. No tricks.\nAnd no ads either.")),
]

// MARK: - Colors and fonts

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

let cream = color(0xF6EEE3)
let violet = color(0xB89CF2)

func roundedFont(size: CGFloat, weight: NSFont.Weight) -> CTFont {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    let descriptor = base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor
    return NSFont(descriptor: descriptor, size: size)! as CTFont
}

// MARK: - Drawing

func image(_ url: URL) -> CGImage {
    guard let image = NSImage(contentsOf: url)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Missing image: \(url.path)")
    }
    return image
}

/// The context's y axis points down, like the screenshots' coordinates.
func makeContext() -> CGContext {
    let context = CGContext(data: nil, width: Int(canvas.width), height: Int(canvas.height), bitsPerComponent: 8,
                            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.translateBy(x: 0, y: canvas.height)
    context.scaleBy(x: 1, y: -1)
    return context
}

/// Draws an image upright in the flipped context.
func draw(_ image: CGImage, in rect: CGRect, context: CGContext) {
    context.saveGState()
    context.translateBy(x: rect.minX, y: rect.maxY)
    context.scaleBy(x: 1, y: -1)
    context.draw(image, in: CGRect(origin: .zero, size: rect.size))
    context.restoreGState()
}

func background(_ context: CGContext) {
    let gradient = CGGradient(colorsSpace: nil, colors: [color(0x2B1D15), color(0x120D0A)] as CFArray, locations: [0, 1])!
    context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: canvas.height), options: [])
    // A soft violet glow behind the phone.
    let glow = CGGradient(colorsSpace: nil, colors: [color(0x6E3FA3, 0.38), color(0x6E3FA3, 0)] as CFArray, locations: [0, 1])!
    context.drawRadialGradient(glow, startCenter: CGPoint(x: canvas.width / 2, y: 1500), startRadius: 0,
                               endCenter: CGPoint(x: canvas.width / 2, y: 1500), endRadius: 1050, options: [])
}

/// Draws centered lines of text, each line's top at `y`; returns the y below the last line.
@discardableResult
func text(_ string: String, font: CTFont, color fill: CGColor, top y: CGFloat, lineHeight: CGFloat, context: CGContext) -> CGFloat {
    var y = y
    for line in string.components(separatedBy: "\n") {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: fill]
        let ctLine = CTLineCreateWithAttributedString(NSAttributedString(string: line, attributes: attributes))
        let width = CTLineGetTypographicBounds(ctLine, nil, nil, nil)
        context.saveGState()
        context.textMatrix = .identity
        context.translateBy(x: (canvas.width - width) / 2, y: y + CTFontGetAscent(font))
        context.scaleBy(x: 1, y: -1)
        context.textPosition = .zero
        CTLineDraw(ctLine, context)
        context.restoreGState()
        y += lineHeight
    }
    return y
}

func caption(_ caption: Caption, context: CGContext) -> CGFloat {
    let below = text(caption.title, font: roundedFont(size: 118, weight: .heavy), color: cream, top: 190, lineHeight: 138, context: context)
    return text(caption.subtitle, font: roundedFont(size: 50, weight: .medium), color: violet, top: below + 34, lineHeight: 64, context: context)
}

/// A phone: the screenshot with rounded corners in a dark bezel, with a shadow.
func phone(_ screenshot: CGImage, frame: CGRect, context: CGContext) {
    let scale = frame.width / CGFloat(screenshot.width)
    let bezel = 30 * scale / 0.78
    let screenRadius = 170 * scale
    let outer = frame.insetBy(dx: -bezel, dy: -bezel)
    let outerPath = CGPath(roundedRect: outer, cornerWidth: screenRadius + bezel, cornerHeight: screenRadius + bezel, transform: nil)
    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: 30), blur: 90, color: color(0x000000, 0.65))
    context.addPath(outerPath)
    context.setFillColor(color(0x0A0706))
    context.fillPath()
    context.restoreGState()
    // A thin warm rim, like a polished edge.
    context.addPath(outerPath)
    context.setStrokeColor(color(0x5A463A))
    context.setLineWidth(4)
    context.strokePath()
    context.saveGState()
    context.addPath(CGPath(roundedRect: frame, cornerWidth: screenRadius, cornerHeight: screenRadius, transform: nil))
    context.clip()
    draw(screenshot, in: frame, context: context)
    context.restoreGState()
}

func drawBear(_ bear: CGImage, height: CGFloat, center x: CGFloat, bottom: CGFloat, context: CGContext) {
    let width = height * CGFloat(bear.width) / CGFloat(bear.height)
    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: 20), blur: 50, color: color(0x000000, 0.5))
    draw(bear, in: CGRect(x: x - width / 2, y: bottom - height, width: width, height: height), context: context)
    context.restoreGState()
}

// MARK: - Pages

let bearArt = image(artFolder.appendingPathComponent("bear.png"))
let birthdayArt = image(artFolder.appendingPathComponent("birthday.png"))
let iconArt = image(URL(fileURLWithPath: "Design/AppIcon-rounded.png"))
try FileManager.default.createDirectory(at: outFolder, withIntermediateDirectories: true)

for language in ["de", "en"] {
    for page in pages {
        let context = makeContext()
        background(context)
        let captionBottom = caption(language == "de" ? page.de : page.en, context: context)
        let phoneTop = max(captionBottom + 90, 760)

        switch page.layout {
        case let .phone(name, bear):
            let screenshot = image(rawFolder.appendingPathComponent("\(language)-\(name).png"))
            let width: CGFloat = 1030
            let height = width * CGFloat(screenshot.height) / CGFloat(screenshot.width)
            phone(screenshot, frame: CGRect(x: (canvas.width - width) / 2, y: phoneTop, width: width, height: height), context: context)
            switch bear {
            case .holdingPresent:
                // Cut off by the bottom edge just above its feet.
                drawBear(bearArt, height: 820, center: 205, bottom: canvas.height + 125, context: context)
            case .partyHat:
                drawBear(birthdayArt, height: 560, center: 1080, bottom: canvas.height - 120, context: context)
            case nil:
                break
            }
        case let .pair(back, front):
            let width: CGFloat = 800
            let backImage = image(rawFolder.appendingPathComponent("\(language)-\(back).png"))
            let frontImage = image(rawFolder.appendingPathComponent("\(language)-\(front).png"))
            let height = width * CGFloat(backImage.height) / CGFloat(backImage.width)
            phone(backImage, frame: CGRect(x: 90, y: phoneTop, width: width, height: height), context: context)
            phone(frontImage, frame: CGRect(x: canvas.width - width - 90, y: phoneTop + 230, width: width, height: height), context: context)
        case .bear:
            let iconSize: CGFloat = 300
            let iconBottom = phoneTop + 40 + iconSize
            draw(iconArt, in: CGRect(x: (canvas.width - iconSize) / 2, y: phoneTop + 40, width: iconSize, height: iconSize), context: context)
            // Centered in the space between the icon and the bottom edge.
            let bearHeight = min(1400, canvas.height - iconBottom - 160)
            let bearBottom = iconBottom + (canvas.height - iconBottom + bearHeight) / 2
            drawBear(bearArt, height: bearHeight, center: canvas.width / 2, bottom: bearBottom, context: context)
        }

        let url = outFolder.appendingPathComponent("\(language)-\(page.name).png")
        let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, context.makeImage()!, nil)
        CGImageDestinationFinalize(destination)
        print(url.lastPathComponent)
    }
}
