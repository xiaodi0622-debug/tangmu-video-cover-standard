import Foundation
import Vision
import CoreImage
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

/// Tang Mu Cover System v4.2 — Apple Vision Accurate Person Matting
/// Purpose: Matte high-res studio portraits (e.g., 唐总人像 (2).jpg / (5).jpg) cleanly
///          to transparent PNG with ZERO AI face drift or body distortion.
/// Compile: swiftc -O matte_tangmu.swift -o matte_tangmu
/// Usage:   ./matte_tangmu <input_studio_photo.jpg> <output_matted.png>
func mattePerson(inputPath: String, outputPath: String) throws {
    let url = URL(fileURLWithPath: inputPath)
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let cgImg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        fatalError("Cannot load \(inputPath)")
    }
    let req = VNGeneratePersonSegmentationRequest()
    req.qualityLevel = .accurate
    req.outputPixelFormat = kCVPixelFormatType_OneComponent8

    let handler = VNImageRequestHandler(cgImage: cgImg, options: [:])
    try handler.perform([req])
    guard let res = req.results?.first as? VNPixelBufferObservation else {
        fatalError("No segmentation result for \(inputPath)")
    }

    let ciImg = CIImage(cgImage: cgImg)
    let maskRaw = CIImage(cvPixelBuffer: res.pixelBuffer)
    let sx = ciImg.extent.width / maskRaw.extent.width
    let sy = ciImg.extent.height / maskRaw.extent.height
    let maskScaled = maskRaw.transformed(by: CGAffineTransform(scaleX: sx, y: sy))
    let clearBg = CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 0)).cropped(to: ciImg.extent)

    let blend = CIFilter(name: "CIBlendWithMask")!
    blend.setValue(ciImg, forKey: kCIInputImageKey)
    blend.setValue(clearBg, forKey: kCIInputBackgroundImageKey)
    blend.setValue(maskScaled, forKey: kCIInputMaskImageKey)

    let ctx = CIContext(options: [.workingColorSpace: CGColorSpaceCreateDeviceRGB()])
    guard let outImg = blend.outputImage,
          let outCG = ctx.createCGImage(outImg, from: ciImg.extent) else {
        fatalError("Render failed")
    }
    let outUrl = URL(fileURLWithPath: outputPath)
    guard let dest = CGImageDestinationCreateWithURL(outUrl as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Cannot write \(outputPath)")
    }
    CGImageDestinationAddImage(dest, outCG, nil)
    CGImageDestinationFinalize(dest)
    print("[OK] Matted: \(outputPath) (\(outCG.width)x\(outCG.height))")
}

let args = CommandLine.arguments
guard args.count == 3 else {
    fatalError("Usage: matte_tangmu <input_photo> <output_png>")
}
try mattePerson(inputPath: args[1], outputPath: args[2])
