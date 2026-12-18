import Foundation
import Vision
import CoreImage
import AppKit

let args = CommandLine.arguments
guard args.count >= 3 else {
    fputs("Usage: person_matte <input.jpg> <output_matte.png>\n", stderr)
    exit(1)
}
let inURL = URL(fileURLWithPath: args[1])
let outURL = URL(fileURLWithPath: args[2])

guard let ciIn = CIImage(contentsOf: inURL) else {
    fputs("Failed to load input image\n", stderr)
    exit(1)
}

let req = VNGeneratePersonSegmentationRequest()
req.qualityLevel = .accurate
req.outputPixelFormat = kCVPixelFormatType_OneComponent8

let handler = VNImageRequestHandler(ciImage: ciIn, options: [:])
try handler.perform([req])

guard let obs = req.results?.first as? VNPixelBufferObservation else {
    fputs("No person segmentation result\n", stderr)
    exit(1)
}

let maskCI = CIImage(cvPixelBuffer: obs.pixelBuffer)
let scaleX = ciIn.extent.width / maskCI.extent.width
let scaleY = ciIn.extent.height / maskCI.extent.height
let scaledMask = maskCI.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

let ctx = CIContext()
guard let cg = ctx.createCGImage(scaledMask, from: ciIn.extent) else {
    fputs("Failed to render matte\n", stderr)
    exit(1)
}
let rep = NSBitmapImageRep(cgImage: cg)
guard let png = rep.representation(using: .png, properties: [:]) else {
    fputs("Failed to encode PNG\n", stderr)
    exit(1)
}
try png.write(to: outURL)
print("Wrote Vision accurate person matte:", outURL.path, cg.width, "x", cg.height)
