import UIKit

enum TicketImage {
    static let ink = UIColor(red: 16.0 / 255.0, green: 17.0 / 255.0, blue: 14.0 / 255.0, alpha: 1)
    static let paper = UIColor(red: 243.0 / 255.0, green: 240.0 / 255.0, blue: 231.0 / 255.0, alpha: 1)
    static let signal = UIColor(red: 1, green: 90.0 / 255.0, blue: 31.0 / 255.0, alpha: 1)
    static let muted = UIColor(red: 168.0 / 255.0, green: 163.0 / 255.0, blue: 150.0 / 255.0, alpha: 1)

    static func make(side: CGFloat = 128) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side))
        return renderer.image { context in
            let rect = CGRect(x: side * 0.14, y: side * 0.24, width: side * 0.72, height: side * 0.52)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: side * 0.08)
            paper.setFill()
            path.fill()
            signal.setFill()
            let stripe = CGRect(x: rect.minX + side * 0.12, y: rect.midY - side * 0.025, width: rect.width * 0.62, height: side * 0.05)
            context.cgContext.fill(stripe)
            paper.setFill()
            let hole = CGRect(x: rect.minX - side * 0.04, y: rect.midY - side * 0.07, width: side * 0.14, height: side * 0.14)
            UIBezierPath(ovalIn: hole).fill()
            ink.setStroke()
            path.lineWidth = side * 0.015
            path.stroke()
        }
    }
}
