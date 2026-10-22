import ImageIO
import UIKit

/// Shrinks photos before they are stored, so a 12-megapixel camera image doesn't bloat the database.
enum ImageDownscaler {
    nonisolated static let maxPixelSize = 1600

    /// Returns JPEG data whose longer side is at most `maxPixelSize`. Smaller images keep their size.
    /// Respects the photo's orientation. Returns `nil` if `data` isn't an image.
    nonisolated static func jpegData(from data: Data, maxPixelSize: Int = maxPixelSize) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image).jpegData(compressionQuality: 0.8)
    }

    /// Same as `jpegData(from:maxPixelSize:)`, but off the main thread.
    @concurrent nonisolated static func downscaled(_ data: Data) async -> Data? {
        jpegData(from: data)
    }
}
