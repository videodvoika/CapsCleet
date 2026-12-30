import CoreGraphics
enum BrandGeometry {
    static let tileSize: CGFloat = 60
    static let dotCenter = CGPoint(x:30,y:16.3)
    static let dotDiameter: CGFloat = 13
    static func bracket(mirrored: Bool) -> CGPath {
        func pt(_ x:CGFloat,_ y:CGFloat)->CGPoint { CGPoint(x:mirrored ? tileSize-x:x,y:y) }
        let p=CGMutablePath()
        p.move(to:pt(21.6,15.8))
        p.addQuadCurve(to:pt(22.3,17.2),control:pt(23.0,15.6))
        p.addCurve(to:pt(16.5,31.5),control1:pt(18.2,21.0),control2:pt(16.5,25.6))
        p.addCurve(to:pt(22.2,46.1),control1:pt(16.5,37.5),control2:pt(18.2,42.8))
        p.addQuadCurve(to:pt(21.5,47.4),control:pt(23.0,47.9))
        p.addCurve(to:pt(13.0,31.5),control1:pt(16.0,44.4),control2:pt(13.0,38.1))
        p.addCurve(to:pt(21.6,15.8),control1:pt(13.0,24.7),control2:pt(16.0,18.8))
        p.closeSubpath()
        return p
    }
}
