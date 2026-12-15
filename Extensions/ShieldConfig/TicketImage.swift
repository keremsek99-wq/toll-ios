import UIKit

enum TicketImage {
    static let ground = UIColor(red: 1, green: 216.0 / 255.0, blue: 77.0 / 255.0, alpha: 1)
    static let text = UIColor(red: 27.0 / 255.0, green: 21.0 / 255.0, blue: 48.0 / 255.0, alpha: 1)
    static let accent = UIColor(red: 1, green: 75.0 / 255.0, blue: 58.0 / 255.0, alpha: 1)
    static let muted = UIColor(red: 91.0 / 255.0, green: 84.0 / 255.0, blue: 112.0 / 255.0, alpha: 1)

    static func make(side: CGFloat = 128) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side))
        return renderer.image { context in
            let rect = CGRect(x: side * 0.14, y: side * 0.24, width: side * 0.72, height: side * 0.52)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: side * 0.08)
            UIColor.white.setFill()
            path.fill()
            accent.setFill()
            let stripe = CGRect(x: rect.minX + side * 0.12, y: rect.midY - side * 0.025, width: rect.width * 0.62, height: side * 0.05)
            context.cgContext.fill(stripe)
            ground.setFill()
            let hole = CGRect(x: rect.minX - side * 0.04, y: rect.midY - side * 0.07, width: side * 0.14, height: side * 0.14)
            UIBezierPath(ovalIn: hole).fill()
            text.setStroke()
            path.lineWidth = side * 0.03
            path.stroke()
        }
    }
}
