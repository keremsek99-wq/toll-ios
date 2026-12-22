import UIKit

/// Shield colours and icon in the Booth Night look: the clerk in a lit booth window on the night ground.
enum TicketImage {
    static let ground = UIColor(red: 18 / 255, green: 15 / 255, blue: 28 / 255, alpha: 1)
    static let text = UIColor.white
    static let muted = UIColor(red: 207 / 255, green: 201 / 255, blue: 221 / 255, alpha: 1)
    static let accent = UIColor(red: 1, green: 75 / 255, blue: 58 / 255, alpha: 1)
    private static let cream = UIColor(red: 243 / 255, green: 237 / 255, blue: 226 / 255, alpha: 1)
    private static let sill = UIColor(red: 217 / 255, green: 207 / 255, blue: 189 / 255, alpha: 1)
    private static let amber = UIColor(red: 1, green: 163 / 255, blue: 71 / 255, alpha: 1)
    private static let ember = UIColor(red: 122 / 255, green: 74 / 255, blue: 85 / 255, alpha: 1)
    private static let glass = UIColor(red: 44 / 255, green: 39 / 255, blue: 66 / 255, alpha: 1)

    static func make(side: CGFloat = 128) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side))
        return renderer.image { context in
            let cg = context.cgContext
            let outer = CGRect(x: 0, y: 0, width: side, height: side)
            cream.setFill()
            UIBezierPath(roundedRect: outer, cornerRadius: side * 0.24).fill()
            let inner = outer.insetBy(dx: side * 0.08, dy: side * 0.08)
            let innerPath = UIBezierPath(roundedRect: inner, cornerRadius: side * 0.16)
            cg.saveGState()
            innerPath.addClip()
            let colors = [amber.cgColor, ember.cgColor, glass.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 0.55, 1]) {
                cg.drawRadialGradient(gradient, startCenter: CGPoint(x: inner.midX, y: inner.minY), startRadius: 0,
                                      endCenter: CGPoint(x: inner.midX, y: inner.minY), endRadius: side, options: [.drawsAfterEndLocation])
            }
            if let clerk = UIImage(named: "clerk-fresh") {
                let width = inner.width * 0.92
                let height = width * clerk.size.height / max(1, clerk.size.width)
                clerk.draw(in: CGRect(x: inner.midX - width / 2, y: inner.maxY - height * 0.92, width: width, height: height))
            }
            cg.restoreGState()
            sill.setFill()
            UIBezierPath(roundedRect: CGRect(x: 0, y: side * 0.84, width: side, height: side * 0.16), cornerRadius: side * 0.06).fill()
        }
    }
}
