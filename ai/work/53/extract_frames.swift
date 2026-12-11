import AVFoundation
import AppKit

let args = CommandLine.arguments
guard args.count == 4, let fps = Double(args[3]) else {
  FileHandle.standardError.write("usage: extract_frames.swift <video> <out-dir> <fps>\n".data(using: .utf8)!)
  exit(2)
}
let asset = AVURLAsset(url: URL(fileURLWithPath: args[1]))
let outDir = URL(fileURLWithPath: args[2])
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.requestedTimeToleranceBefore = .zero
generator.requestedTimeToleranceAfter = .zero

let duration = CMTimeGetSeconds(asset.duration)
var index = 0
var t = 0.0
while t < duration {
  let image = try generator.copyCGImage(at: CMTime(seconds: t, preferredTimescale: 600), actualTime: nil)
  let rep = NSBitmapImageRep(cgImage: image)
  let data = rep.representation(using: .png, properties: [:])!
  try data.write(to: outDir.appendingPathComponent(String(format: "%04d.png", index)))
  index += 1
  t += 1.0 / fps
}
print("\(index) frames, \(duration)s")
