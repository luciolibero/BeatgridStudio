import AppKit

let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

let rect = NSRect(origin: .zero, size: size)
let path = NSBezierPath(roundedRect: rect.insetBy(dx: 40, dy: 40), xRadius: 210, yRadius: 210)

let gradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.14, green: 0.12, blue: 0.18, alpha: 1.0),
    NSColor(calibratedRed: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
])!
gradient.draw(in: path, angle: -90)

// Bordo dorato/arancio
NSColor(calibratedRed: 1.0, green: 0.58, blue: 0.12, alpha: 0.65).setStroke()
path.lineWidth = 14
path.stroke()

// Disegna linee verticali della Beat-Grid
NSColor(calibratedRed: 1.0, green: 0.55, blue: 0.1, alpha: 0.22).setStroke()
for x in stride(from: 212.0, through: 812.0, by: 150.0) {
    let gridLine = NSBezierPath()
    gridLine.lineWidth = 10
    gridLine.move(to: NSPoint(x: x, y: 160))
    gridLine.line(to: NSPoint(x: x, y: 864))
    gridLine.stroke()
}

// Disegna simbolo SF Symbol metronome in alto
if let symbol = NSImage(systemSymbolName: "metronome.fill", accessibilityDescription: nil) {
    let config = NSImage.SymbolConfiguration(pointSize: 340, weight: .bold)
        .applying(.init(paletteColors: [NSColor(calibratedRed: 1.0, green: 0.60, blue: 0.05, alpha: 1.0)]))
    if let colored = symbol.withSymbolConfiguration(config) {
        let symSize = colored.size
        let symRect = NSRect(
            x: (size.width - symSize.width) / 2,
            y: 370,
            width: symSize.width,
            height: symSize.height
        )
        colored.draw(in: symRect)
    }
}

// Monogramma "LA" + "LUCIO ARDITO" in basso
let paragraph = NSMutableParagraphStyle()
paragraph.alignment = .center

let initialsAttrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 150, weight: .heavy),
    .foregroundColor: NSColor.white,
    .paragraphStyle: paragraph
]
let initials = NSAttributedString(string: "LA", attributes: initialsAttrs)
initials.draw(in: NSRect(x: 100, y: 195, width: 824, height: 175))

let nameAttrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 48, weight: .bold),
    .foregroundColor: NSColor(calibratedRed: 1.0, green: 0.65, blue: 0.15, alpha: 1.0),
    .paragraphStyle: paragraph,
    .kern: 6.0
]
let nameStr = NSAttributedString(string: "LUCIO ARDITO", attributes: nameAttrs)
nameStr.draw(in: NSRect(x: 100, y: 120, width: 824, height: 70))

image.unlockFocus()

if let tiffData = image.tiffRepresentation,
   let bitmap = NSBitmapImageRep(data: tiffData),
   let pngData = bitmap.representation(using: .png, properties: [:]) {
    let outPath = CommandLine.arguments.count > 1
        ? CommandLine.arguments[1]
        : URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("icon_1024.png").path
    let outURL = URL(fileURLWithPath: outPath)
    try? pngData.write(to: outURL)
    print("Icona generata in: \(outURL.path)")
}
