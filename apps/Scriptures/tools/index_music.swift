import Foundation
import PDFKit
import AppKit
import Vision

guard CommandLine.arguments.count >= 3 else {
    fputs("usage: index_music book.pdf out.json\n", stderr)
    exit(1)
}

let pdfPath = CommandLine.arguments[1]
let outPath = CommandLine.arguments[2]
guard let doc = PDFDocument(url: URL(fileURLWithPath: pdfPath)) else {
    fputs("cannot open \(pdfPath)\n", stderr)
    exit(1)
}

func ocr(page: PDFPage) -> [String] {
    let bounds = page.bounds(for: .mediaBox)
    let scale: CGFloat = 1.4
    let size = NSSize(width: bounds.width * scale, height: bounds.height * scale)
    let img = NSImage(size: size)
    img.lockFocus()
    if let ctx = NSGraphicsContext.current?.cgContext {
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fill(CGRect(origin: .zero, size: size))
        ctx.saveGState()
        ctx.scaleBy(x: scale, y: scale)
        page.draw(with: .mediaBox, to: ctx)
        ctx.restoreGState()
    }
    img.unlockFocus()
    guard let tiff = img.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let cg = rep.cgImage else { return [] }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .fast
    req.usesLanguageCorrection = false
    let handler = VNImageRequestHandler(cgImage: cg, options: [:])
    try? handler.perform([req])
    return (req.results ?? []).compactMap { $0.topCandidates(1).first?.string }
}

var pages: [[String: Any]] = []
for i in 0..<doc.pageCount {
    guard let page = doc.page(at: i) else { continue }
    let lines = Array(ocr(page: page).prefix(10))
    pages.append(["page": i + 1, "lines": lines])
    if i % 40 == 0 {
        fputs("ocr \(i + 1)/\(doc.pageCount)\n", stderr)
    }
}

let data = try! JSONSerialization.data(withJSONObject: pages, options: [.prettyPrinted])
try! data.write(to: URL(fileURLWithPath: outPath))
fputs("wrote \(outPath) pages \(pages.count)\n", stderr)
