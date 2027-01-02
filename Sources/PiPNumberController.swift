import Foundation
import AVKit
import AVFoundation
import CoreMedia
import CoreVideo
import CoreGraphics
import UIKit
import CoreImage

final class PiPNumberController: NSObject, ObservableObject {
    @Published private(set) var isPictureInPictureActive = false
    @Published private(set) var statusMessage = "Đang kiểm tra khả năng PiP…"
    @Published private(set) var pixelBufferPreview: UIImage?

    private let ciContext = CIContext()

    let displayLayer = AVSampleBufferDisplayLayer()

    private var pipController: AVPictureInPictureController?
    private var timer: DispatchSourceTimer?
    private var formatDescription: CMVideoFormatDescription?
    private var frameNumber: Int64 = 0
    private var frameDiagnostic = "Chưa tạo khung hình."
    private var layerReadyDiagnostic: String {
        if #available(iOS 17.4, *) {
            return "\(displayLayer.isReadyForDisplay)"
        } else {
            return "Không hỗ trợ trên iOS này"
        }
    }
    private let width = 640
    private let height = 360

    var isPictureInPictureSupported: Bool {
        AVPictureInPictureController.isPictureInPictureSupported()
    }

    func prepare() {
        guard isPictureInPictureSupported else {
            statusMessage = "Thiết bị hoặc iOS hiện tại không hỗ trợ PiP."
            return
        }

        displayLayer.videoGravity = .resizeAspect
        displayLayer.backgroundColor = UIColor.black.cgColor

        let source = AVPictureInPictureController.ContentSource(
            sampleBufferDisplayLayer: displayLayer,
            playbackDelegate: self
        )
        pipController = AVPictureInPictureController(contentSource: source)
        pipController?.delegate = self
        pipController?.canStartPictureInPictureAutomaticallyFromInline = false

        statusMessage =
            "PiP supported: \(AVPictureInPictureController.isPictureInPictureSupported())\n" +
            "Controller created: \(pipController != nil)\n" +
            "PiP possible: \(pipController?.isPictureInPicturePossible ?? false)"
    }

    func startPictureInPicture() {
        guard isPictureInPictureSupported else {
            statusMessage = "Thiết bị không hỗ trợ PiP."
            return
        }

        if pipController == nil {
            prepare()
        }

        guard let controller = pipController else { return }

        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .moviePlayback,
                options: []
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            statusMessage = "Không bật được phiên phát: \(error.localizedDescription)"
            return
        }

    frameNumber = 0
    formatDescription = nil
    displayLayer.flush()

    enqueueFrame()
    startFrameTimer()

    statusMessage = "Đang chờ iOS chuẩn bị PiP..."

    waitForPiPReady(controller, attemptsRemaining: 50)
}

private func waitForPiPReady(
    _ controller: AVPictureInPictureController,
    attemptsRemaining: Int
) {
    guard attemptsRemaining > 0 else {
        statusMessage =
            "PiP possible: \(controller.isPictureInPicturePossible)\n" +
            "Layer status: \(displayLayer.status.rawValue)\n" +
            "Layer ready for display: \(layerReadyDiagnostic)\n" +
            "Layer accepts data: \(displayLayer.isReadyForMoreMediaData)\n" +
            "Layer status: \(displayLayer.status.rawValue)\n" +
            "Layer error: \(displayLayer.error?.localizedDescription ?? "Không có")\n" +
            "Frame diagnostic: \(frameDiagnostic)"

        stopFrameTimer()
        return
    }

    if displayLayer.status == .failed {
        statusMessage =
            "Lỗi hiển thị khung hình: " +
            "\(displayLayer.error?.localizedDescription ?? "Không rõ")"

        stopFrameTimer()
        return
    }

    if controller.isPictureInPicturePossible {

        statusMessage = "iOS đã sẵn sàng. Đang mở PiP..."
        controller.startPictureInPicture()
        return
    }

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        [weak self, weak controller] in

        guard let self = self,
              let controller = controller else {
            return
        }

        self.waitForPiPReady(
            controller,
            attemptsRemaining: attemptsRemaining - 1
        )
    }
}

    private func startFrameTimer() {
        stopFrameTimer()
        let newTimer = DispatchSource.makeTimerSource(queue: DispatchQueue.main)
        newTimer.schedule(deadline: .now() + 0.2, repeating: 1.0)
        newTimer.setEventHandler { [weak self] in self?.enqueueFrame() }
        timer = newTimer
        newTimer.resume()
    }

    private func stopFrameTimer() {
        timer?.cancel()
        timer = nil
    }

    private func enqueueFrame() {
        guard let pixelBuffer = makePixelBuffer() else {
        frameDiagnostic = "LỖI: Không tạo được PixelBuffer."
        return
    }

    if formatDescription == nil {
        let formatResult = CMVideoFormatDescriptionCreateForImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescriptionOut: &formatDescription
        )

        guard formatResult == noErr else {
            frameDiagnostic = "LỖI FormatDescription: \(formatResult)"
            return
        }
    }

    guard let format = formatDescription else {
        frameDiagnostic = "LỖI: FormatDescription không tồn tại."
        return
    }

    var timing = CMSampleTimingInfo(
        duration: CMTime(value: 1, timescale: 1),
        presentationTimeStamp: CMTime(value: frameNumber, timescale: 1),
        decodeTimeStamp: .invalid
    )

    var sampleBuffer: CMSampleBuffer?

    let result = CMSampleBufferCreateReadyWithImageBuffer(
        allocator: kCFAllocatorDefault,
        imageBuffer: pixelBuffer,
        formatDescription: format,
        sampleTiming: &timing,
        sampleBufferOut: &sampleBuffer
    )

    guard result == noErr, let sampleBuffer = sampleBuffer else {
        frameDiagnostic = "LỖI SampleBuffer: \(result)"
        return
    }

    if let attachments = CMSampleBufferGetSampleAttachmentsArray(
        sampleBuffer,
        createIfNecessary: true
    ), CFArrayGetCount(attachments) > 0 {

        let attachment = unsafeBitCast(
            CFArrayGetValueAtIndex(attachments, 0),
            to: CFMutableDictionary.self
        )

        CFDictionarySetValue(
            attachment,
            Unmanaged.passUnretained(
                kCMSampleAttachmentKey_DisplayImmediately
            ).toOpaque(),
            Unmanaged.passUnretained(kCFBooleanTrue).toOpaque()
        )
    }

    if displayLayer.status == .failed {
        displayLayer.flush()
    }

    displayLayer.enqueue(sampleBuffer)
    frameDiagnostic =
        "Đã enqueue frame \(frameNumber), layer status: \(displayLayer.status.rawValue)"
    frameNumber += 1
}

    
private func makePixelBuffer() -> CVPixelBuffer? {
    let attributes: [CFString: Any] = [
        kCVPixelBufferCGImageCompatibilityKey: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey: true,
        kCVPixelBufferWidthKey: width,
        kCVPixelBufferHeightKey: height,
        kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
        kCVPixelBufferIOSurfacePropertiesKey: [:] as CFDictionary
    ]

    var pixelBuffer: CVPixelBuffer?

    let result = CVPixelBufferCreate(
        kCFAllocatorDefault,
        width,
        height,
        kCVPixelFormatType_32BGRA,
        attributes as CFDictionary,
        &pixelBuffer
    )

    guard result == kCVReturnSuccess,
          let buffer = pixelBuffer else {
        frameDiagnostic = "LỖI PixelBuffer: \(result)"
        return nil
    }

    CVPixelBufferLockBaseAddress(buffer, [])

    guard let baseAddress = CVPixelBufferGetBaseAddress(buffer),
          let context = CGContext(
            data: baseAddress,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo:
                CGBitmapInfo.byteOrder32Little.rawValue |
                CGImageAlphaInfo.premultipliedFirst.rawValue
          ) else {
        CVPixelBufferUnlockBaseAddress(buffer, [])
        frameDiagnostic = "LỖI: Không tạo được CGContext."
        return nil
    }

    context.translateBy(x: CGFloat(width), y: CGFloat(height))
    context.rotate(by: .pi)
    context.translateBy(x: CGFloat(width), y: 0)
    context.scaleBy(x: -1, y: 1)
    context.setFillColor(
        UIColor(red: 0.055, green: 0.09, blue: 0.13, alpha: 1).cgColor
    )
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    drawCentered(
        "TỐC ĐỘ TỐI ĐA" as NSString,
        attributes: [
            .font: UIFont.systemFont(ofSize: 34, weight: .bold),
            .foregroundColor: UIColor.white
        ],
        y: 42,
        in: context
    )

    drawCentered(
        "50" as NSString,
        attributes: [
            .font: UIFont.systemFont(ofSize: 150, weight: .heavy),
            .foregroundColor: UIColor.systemGreen
        ],
        y: 94,
        in: context
    )

    drawCentered(
        "km/h" as NSString,
        attributes: [
            .font: UIFont.systemFont(ofSize: 38, weight: .semibold),
            .foregroundColor: UIColor.white
        ],
        y: 265,
        in: context
    )

    CVPixelBufferUnlockBaseAddress(buffer, [])

    // Chuyển trực tiếp PixelBuffer thành UIImage để kiểm tra độc lập.
    let ciImage = CIImage(cvPixelBuffer: buffer)

    if let cgImage = ciContext.createCGImage(
        ciImage,
        from: CGRect(x: 0, y: 0, width: width, height: height)
    ) {
        pixelBufferPreview = UIImage(cgImage: cgImage)
        frameDiagnostic = "Đã tạo UIImage từ PixelBuffer."
    } else {
        frameDiagnostic = "LỖI: Không chuyển được PixelBuffer thành UIImage."
    }

    return buffer
}


    private func drawCentered(
        _ text: NSString,
        attributes: [NSAttributedString.Key: Any],
        y: CGFloat,
        in context: CGContext
    ) {
        let size = text.size(withAttributes: attributes)
        let rect = CGRect(
            x: (CGFloat(width) - size.width) / 2,
            y: y,
            width: size.width,
            height: size.height
        )
        UIGraphicsPushContext(context)
        text.draw(in: rect, withAttributes: attributes)
        UIGraphicsPopContext()
    }
}

extension PiPNumberController: AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerDidStartPictureInPicture(
        _ pictureInPictureController: AVPictureInPictureController
    ) {
        DispatchQueue.main.async {
            self.isPictureInPictureActive = true
            self.statusMessage = "PiP đang hoạt động. Hãy mở Google Maps để kiểm tra."
        }
    }

    func pictureInPictureControllerDidStopPictureInPicture(
        _ pictureInPictureController: AVPictureInPictureController
    ) {
        DispatchQueue.main.async {
            self.isPictureInPictureActive = false
            self.statusMessage = "PiP đã đóng."
            self.stopFrameTimer()
            try? AVAudioSession.sharedInstance().setActive(false)
        }
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: Error
    ) {
        DispatchQueue.main.async {
            self.statusMessage = "Không mở được PiP: \(error.localizedDescription)"
            self.stopFrameTimer()
        }
    }
    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        didTransitionToRenderSize newRenderSize: CMVideoDimensions
    ) {
        // Không cần xử lý gì trong bản thử nghiệm này.
    }
}

extension PiPNumberController: AVPictureInPictureSampleBufferPlaybackDelegate {
    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        setPlaying playing: Bool
    ) {
        if playing {
            startFrameTimer()
        } else {
            stopFrameTimer()
        }
    }

    func pictureInPictureControllerIsPlaybackPaused(
        _ pictureInPictureController: AVPictureInPictureController
    ) -> Bool {
        return timer == nil
    }

    func pictureInPictureControllerTimeRangeForPlayback(
        _ pictureInPictureController: AVPictureInPictureController
    ) -> CMTimeRange {
        return CMTimeRange(
            start: .zero,
            duration: CMTime(value: 10_000_000, timescale: 1)
        )
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        skipByInterval interval: CMTime,
        completion: @escaping () -> Void
    ) {
        completion()
    }
}
