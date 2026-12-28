import AppKit
let dir=URL(fileURLWithPath:CommandLine.arguments[1])
for n in [16,32,128,256,512] {
 for scale in [1,2] {
  let px=n*scale
  let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:px,pixelsHigh:px,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
  NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:rep)
  let t=AffineTransform(scale:CGFloat(px)/1024)
  (t as NSAffineTransform).concat()
  let path=NSBezierPath(roundedRect:NSRect(x:72,y:72,width:880,height:880),xRadius:200,yRadius:200)
  NSGradient(starting:NSColor(srgbRed:0.22,green:0.24,blue:0.36,alpha:1),ending:NSColor(srgbRed:0.03,green:0.07,blue:0.15,alpha:1))!.draw(in:path,angle:-80)
  NSColor(srgbRed:1,green:0.72,blue:0.25,alpha:1).set()
  let ring=NSBezierPath()
  ring.appendArc(withCenter:NSPoint(x:502,y:524),radius:276,startAngle:-34,endAngle:291)
  ring.lineWidth=72;ring.lineCapStyle = .round;ring.stroke()
  let tail=NSBezierPath();tail.move(to:NSPoint(x:650,y:359));tail.line(to:NSPoint(x:801,y:208));tail.lineWidth=72;tail.lineCapStyle = .round;tail.stroke()
  NSColor.white.setFill()
  // Layered scripts inside the suite's Q.
  let sheets = NSBezierPath()
  sheets.move(to:NSPoint(x:502,y:680))
  sheets.line(to:NSPoint(x:682,y:598))
  sheets.line(to:NSPoint(x:502,y:516))
  sheets.line(to:NSPoint(x:322,y:598))
  sheets.close()
  sheets.fill()
  NSColor.white.setStroke()
  for y:CGFloat in [518,444] {
    let edge=NSBezierPath()
    edge.move(to:NSPoint(x:344,y:y))
    edge.line(to:NSPoint(x:502,y:y-72))
    edge.line(to:NSPoint(x:660,y:y))
    edge.lineWidth=40
    edge.lineJoinStyle = .round
    edge.lineCapStyle = .round
    edge.stroke()
  }
  NSGraphicsContext.current=nil
  try rep.representation(using:.png,properties:[:])!.write(to:dir.appendingPathComponent("icon_\(n)x\(n)"+(scale==2 ? "@2x":"")+".png"))
 }
}
