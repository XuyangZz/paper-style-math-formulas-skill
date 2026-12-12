// pdf2png.swift: rasterize one page of a PDF to PNG with CoreGraphics (no GUI, no extra dependencies).
// usage: pdf2png in.pdf out.png [scale=2.5] [page=1]
import Foundation
import CoreGraphics
import ImageIO

func fail(_ msg: String, _ code: Int32 = 1) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(code)
}

let args = CommandLine.arguments
guard args.count >= 3 else { fail("usage: pdf2png in.pdf out.png [scale] [page]", 2) }
let scale = CGFloat(args.count > 3 ? (Double(args[3]) ?? 2.5) : 2.5)
let pageNo = args.count > 4 ? (Int(args[4]) ?? 1) : 1

guard let doc = CGPDFDocument(URL(fileURLWithPath: args[1]) as CFURL) else { fail("cannot open \(args[1])") }
guard let page = doc.page(at: pageNo) else { fail("no page \(pageNo) (document has \(doc.numberOfPages))") }

let box = page.getBoxRect(.mediaBox)
let w = Int((box.width * scale).rounded()), h = Int((box.height * scale).rounded())
guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("cannot create bitmap context") }
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
ctx.scaleBy(x: scale, y: scale)
ctx.translateBy(x: -box.minX, y: -box.minY)
ctx.drawPDFPage(page)

guard let img = ctx.makeImage(),
      let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, "public.png" as CFString, 1, nil)
else { fail("cannot create image") }
CGImageDestinationAddImage(dest, img, nil)
exit(CGImageDestinationFinalize(dest) ? 0 : 1)
