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
  NSGradient(starting:NSColor(srgbRed:0.12,green:0.27,blue:0.34,alpha:1),ending:NSColor(srgbRed:0.03,green:0.07,blue:0.15,alpha:1))!.draw(in:path,angle:-80)
  NSColor(srgbRed:0.46,green:0.96,blue:0.81,alpha:1).set()
  let ring=NSBezierPath()
  ring.appendArc(withCenter:NSPoint(x:502,y:524),radius:276,startAngle:-34,endAngle:291)
  ring.lineWidth=72;ring.lineCapStyle = .round;ring.stroke()
  let tail=NSBezierPath();tail.move(to:NSPoint(x:650,y:359));tail.line(to:NSPoint(x:801,y:208));tail.lineWidth=72;tail.lineCapStyle = .round;tail.stroke()
  NSColor.white.setFill()
  let play=NSBezierPath();play.move(to:NSPoint(x:432,y:660));play.line(to:NSPoint(x:642,y:524));play.line(to:NSPoint(x:432,y:388));play.close();play.fill()
  NSGraphicsContext.current=nil
  try rep.representation(using:.png,properties:[:])!.write(to:dir.appendingPathComponent("icon_\(n)x\(n)"+(scale==2 ? "@2x":"")+".png"))
 }
}
