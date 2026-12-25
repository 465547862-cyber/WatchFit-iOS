import SwiftUI
import AVFoundation
import PhotosUI
import Vision

struct FormCheckSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var camera = LivePoseCameraController()

    @State private var selectedExercise: FormExerciseType = .squat
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isCritiquing = false
    @State private var critiqueResult: FormCritiqueResult? = nil
    @State private var critiqueError: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 12) {
                    // Exercise Selector Bar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(FormExerciseType.allCases) { ex in
                                Button(ex.rawValue) {
                                    selectedExercise = ex
                                    camera.selectedExercise = ex
                                }
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(selectedExercise == ex ? Color(red: 0.57, green: 0.91, blue: 0.16) : Color(white: 0.16))
                                .foregroundColor(selectedExercise == ex ? .black : .white)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 14)
                    }

                    // Camera Preview + Real-Time Vision Skeleton Overlay
                    ZStack(alignment: .topTrailing) {
                        if camera.cameraAvailable {
                            CameraPreviewLayerView(session: camera.session)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        } else {
                            VStack(spacing: 10) {
                                Image(systemName: "video.slash.fill").font(.largeTitle).foregroundColor(.secondary)
                                Text("请开启相机权限，或直接从相册选动作照片进行 AI 纠错")
                                    .font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(white: 0.11))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        }

                        // Real-time Skeleton Overlay
                        Canvas { context, size in
                            let joints = camera.normalizedJoints
                            for (a, b) in LivePoseCameraController.bonePairs {
                                if let pa = joints[a], let pb = joints[b] {
                                    let p1 = CGPoint(x: pa.x * size.width, y: (1 - pa.y) * size.height)
                                    let p2 = CGPoint(x: pb.x * size.width, y: (1 - pb.y) * size.height)
                                    var path = Path()
                                    path.move(to: p1)
                                    path.addLine(to: p2)
                                    context.stroke(path, with: .color(camera.isGoodForm ? Color(red: 0.57, green: 0.91, blue: 0.16) : .orange), lineWidth: 3)
                                }
                            }
                            for (_, pt) in joints {
                                let p = CGPoint(x: pt.x * size.width, y: (1 - pt.y) * size.height)
                                let rect = CGRect(x: p.x - 4.5, y: p.y - 4.5, width: 9, height: 9)
                                context.fill(Path(ellipseIn: rect), with: .color(.cyan))
                            }
                        }
                        .allowsHitTesting(false)

                        // Top-right HUD: Joint Angle + Switch Camera
                        VStack(alignment: .trailing, spacing: 8) {
                            Text(camera.liveAngleText)
                                .font(.caption.bold().monospacedDigit())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.black.opacity(0.68))
                                .foregroundColor(.cyan)
                                .clipShape(Capsule())

                            Button {
                                camera.toggleCamera()
                            } label: {
                                Image(systemName: "arrow.triangle.2.circlepath.camera.fill")
                                    .font(.title3)
                                    .padding(9)
                                    .background(Color.black.opacity(0.68))
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(12)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 360)
                    .padding(.horizontal, 14)

                    // Live Offline Vision Feedback Banner
                    HStack(spacing: 10) {
                        Image(systemName: camera.isGoodForm ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(camera.isGoodForm ? Color(red: 0.57, green: 0.91, blue: 0.16) : .orange)
                        Text(camera.liveFeedback)
                            .font(.caption.bold())
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(12)
                    .background(Color(white: 0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 14)

                    // Action Buttons: AI Deep Critique (Capture / Album)
                    HStack(spacing: 10) {
                        Button {
                            if let frame = camera.captureCurrentFrame() {
                                Task { await runCritique(image: frame) }
                            } else {
                                critiqueError = "当前未捕获到画面，可直接从右侧相册选择动作照片"
                            }
                        } label: {
                            Label(isCritiquing ? "AI 点评中..." : "抓拍 AI 深度纠错", systemImage: "sparkles")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(isCritiquing)

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("相册分析", systemImage: "photo")
                                .font(.subheadline.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(Color(white: 0.16))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal, 14)

                    if let err = critiqueError {
                        Text(err).font(.caption).foregroundColor(.orange).padding(.horizontal, 16)
                    }

                    // AI Critique Result Card
                    if let res = critiqueResult {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("AI 动作评估").font(.headline)
                                    Spacer()
                                    Text("\(res.score) 分")
                                        .font(.headline.bold())
                                        .foregroundColor(res.score >= 80 ? Color(red: 0.57, green: 0.91, blue: 0.16) : .orange)
                                }
                                Text(res.summary).font(.caption).foregroundColor(.secondary)

                                ForEach(res.goodPoints, id: \.self) { g in
                                    Text("✓ \(g)").font(.caption).foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                                }
                                ForEach(res.corrections, id: \.self) { c in
                                    Text("→ 建议调整：\(c)").font(.caption).foregroundColor(.orange)
                                }
                                Text("护关节提示：\(res.safetyTip)").font(.caption2).foregroundColor(.cyan)
                            }
                            .padding(14)
                            .background(Color(white: 0.11))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal, 14)
                        }
                    } else {
                        Spacer()
                    }
                }
                .padding(.top, 6)
            }
            .navigationTitle("AI 相机动作纠错")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
            .onAppear {
                camera.selectedExercise = selectedExercise
                camera.start()
            }
            .onDisappear {
                camera.stop()
            }
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await runCritique(image: img)
                    }
                }
            }
        }
    }

    private func runCritique(image: UIImage) async {
        isCritiquing = true
        critiqueError = nil
        defer { isCritiquing = false }
        do {
            critiqueResult = try await FormVisionCoach.shared.critique(image: image, exercise: selectedExercise)
        } catch {
            critiqueError = error.localizedDescription
        }
    }
}

struct CameraPreviewLayerView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}

    final class PreviewUIView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}
