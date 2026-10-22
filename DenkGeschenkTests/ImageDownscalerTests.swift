import Testing
import UIKit
@testable import DenkGeschenk

@MainActor
struct ImageDownscalerTests {
    func pngData(width: Int, height: Int) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        return renderer.pngData { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    func pixelSize(of data: Data) -> CGSize? {
        UIImage(data: data).map { CGSize(width: $0.size.width * $0.scale, height: $0.size.height * $0.scale) }
    }

    @Test func shrinksLargeImagesToMaxSize() throws {
        let data = try #require(ImageDownscaler.jpegData(from: pngData(width: 3000, height: 2000)))
        let size = try #require(pixelSize(of: data))
        #expect(max(size.width, size.height) == CGFloat(ImageDownscaler.maxPixelSize))
        #expect(abs(size.width / size.height - 1.5) < 0.01)
    }

    @Test func keepsSmallImagesAtTheirSize() throws {
        let data = try #require(ImageDownscaler.jpegData(from: pngData(width: 400, height: 300)))
        #expect(pixelSize(of: data) == CGSize(width: 400, height: 300))
    }

    @Test func rejectsNonImageData() {
        #expect(ImageDownscaler.jpegData(from: Data("kein Bild".utf8)) == nil)
    }
}
