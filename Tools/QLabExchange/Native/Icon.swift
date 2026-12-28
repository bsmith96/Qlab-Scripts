import AppKit
for n in [16,32,128,256,512] {
    for scale in 1...2 {
        let side = n * scale
        let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:side,pixelsHigh:side,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
        let t = NSAffineTransform()
        t.scale(by:CGFloat(side)/1024)
        t.concat()
        let tile = NSBezierPath(roundedRect:NSRect(x:64,y:64,width:896,height:896),xRadius:210,yRadius:210)
        NSGradient(starting:NSColor(srgbRed:0.14,green:0.22,blue:0.39,alpha:1),ending:NSColor(srgbRed:0.025,green:0.04,blue:0.13,alpha:1))!.draw(in:tile,angle:-65)
        for flip in [false,true] {
            let arrow = NSBezierPath()
            arrow.move(to:NSPoint(x:235,y:621))
            arrow.line(to:NSPoint(x:755,y:621))
            arrow.move(to:NSPoint(x:630,y:750))
            arrow.line(to:NSPoint(x:765,y:621))
            arrow.line(to:NSPoint(x:630,y:492))
            arrow.lineWidth = 92
            arrow.lineCapStyle = .round
            arrow.lineJoinStyle = .round
            (flip ? NSColor.white : NSColor(srgbRed:0.15,green:0.91,blue:0.85,alpha:1)).setStroke()
            arrow.stroke()
            let rotate = NSAffineTransform()
            rotate.translateX(by:1024,yBy:1024)
            rotate.rotate(byDegrees:180)
            rotate.concat()
        }
        NSGraphicsContext.current = nil
        let file = CommandLine.arguments[1] + "/icon_\(n)x\(n)" + (scale == 2 ? "@2x" : "") + ".png"
        try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:file))
    }
}
