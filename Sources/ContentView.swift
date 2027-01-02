import SwiftUI
import AVKit

struct ContentView: View {
    @EnvironmentObject private var pip: PiPNumberController

    var body: some View {
        VStack(spacing: 20) {
            Text("SPEEDLIMIT VN")
                .font(.system(size: 25, weight: .bold, design: .rounded))

            Text("THỬ NGHIỆM CỬA SỔ PiP")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            SampleBufferPreview(displayLayer: pip.displayLayer)
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            VStack(spacing: 8) {
                Text("KIỂM TRA PIXELBUFFER → UIImage")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

            if let image = pip.pixelBufferPreview {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 170)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            } else {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.black)
                    .frame(height: 170)
                    .overlay {
                        Text("Chưa có hình ảnh PixelBuffer")
                            .foregroundStyle(.white)
                    }
            }
        }

            Button {
                pip.startPictureInPicture()
            } label: {
                Label("BẬT CỬA SỔ NỔI 50 km/h", systemImage: "pip")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.green, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.black)
            }
            .disabled(!pip.isPictureInPictureSupported || pip.isPictureInPictureActive)

            Text(pip.statusMessage)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 60)

            VStack(alignment: .leading, spacing: 9) {
                Text("CÁCH THỬ")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text("1. Nhấn nút BẬT CỬA SỔ NỔI.")
                Text("2. Chờ cửa sổ PiP xuất hiện.")
                Text("3. Mở Google Maps.")
                Text("4. Kiểm tra số 50 có còn hiển thị phía trên Google Maps không.")
            }
            .font(.system(size: 14))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))

            Text("Lưu ý: thử nghiệm này dùng khung PiP hình chữ nhật có nền tối, không phải bong bóng trong suốt giống VIETMAP OMNI.")
                .font(.caption)
                .foregroundStyle(.orange)
                .multilineTextAlignment(.center)

            Spacer(minLength: 0)
        }
        .padding(20)
        .onAppear { pip.prepare() }
    }
}


private final class SampleBufferPreviewView: UIView {
    let displayLayer: AVSampleBufferDisplayLayer

    init(displayLayer: AVSampleBufferDisplayLayer) {
        self.displayLayer = displayLayer
        super.init(frame: .zero)

        backgroundColor = .black
        displayLayer.videoGravity = .resizeAspect
        layer.addSublayer(displayLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        displayLayer.frame = bounds
    }
}

struct SampleBufferPreview: UIViewRepresentable {
    let displayLayer: AVSampleBufferDisplayLayer

    func makeUIView(context: Context) -> SampleBufferPreviewView {
        SampleBufferPreviewView(displayLayer: displayLayer)
    }

    func updateUIView(
        _ uiView: SampleBufferPreviewView,
        context: Context
    ) {
        uiView.displayLayer.frame = uiView.bounds
    }
}

