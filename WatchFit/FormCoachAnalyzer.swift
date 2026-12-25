import Foundation
import AVFoundation
import Vision
import UIKit

enum FormExerciseType: String, CaseIterable, Identifiable {
    case squat = "杠铃深蹲"
    case deadlift = "罗马尼亚硬拉"
    case bench = "卧推"
    case overheadPress = "哑铃推举"
    case latPulldown = "高位下拉"
    case lateralRaise = "侧平举"

    var id: String { rawValue }
}

struct FormCritiqueResult: Codable {
    var score: Int
    var summary: String
    var goodPoints: [String]
    var corrections: [String]
    var safetyTip: String
}

// MARK: - Live Apple Vision Body Pose Camera Controller (100% On-Device, Offline)
final class LivePoseCameraController: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var normalizedJoints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
    @Published var liveFeedback: String = "请将全身或上半身置于画面内，开始实时姿态分析"
    @Published var liveAngleText: String = "--°"
    @Published var isGoodForm: Bool = true
    @Published var isUsingFrontCamera: Bool = true
    @Published var cameraAvailable: Bool = true

    let session = AVCaptureSession()
    var selectedExercise: FormExerciseType = .squat

    private let videoQueue = DispatchQueue(label: "com.watchfit.pose.camera")
    private var lastFrameBuffer: CVPixelBuffer?
    private var frameCounter = 0

    static let bonePairs: [(VNHumanBodyPoseObservation.JointName, VNHumanBodyPoseObservation.JointName)] = [
        (.neck, .leftShoulder), (.neck, .rightShoulder),
        (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip), (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee), (.rightKnee, .rightAnkle)
    ]

    func start() {
        videoQueue.async { [weak self] in
            self?.configureSession(front: self?.isUsingFrontCamera ?? true)
        }
    }

    func stop() {
        videoQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
        }
    }

    func toggleCamera() {
        isUsingFrontCamera.toggle()
        let useFront = isUsingFrontCamera
        videoQueue.async { [weak self] in
            self?.configureSession(front: useFront)
        }
    }

    func captureCurrentFrame() -> UIImage? {
        guard let pb = lastFrameBuffer else { return nil }
        let ciImage = CIImage(cvPixelBuffer: pb)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: 1.0, orientation: isUsingFrontCamera ? .leftMirrored : .right)
    }

    private func configureSession(front: Bool) {
        session.beginConfiguration()
        session.sessionPreset = .high
        session.inputs.forEach { session.removeInput($0) }
        session.outputs.forEach { session.removeOutput($0) }

        let position: AVCaptureDevice.Position = front ? .front : .back
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.cameraAvailable = false }
            return
        }

        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: videoQueue)
        if session.canAddOutput(output) {
            session.addOutput(output)
        }
        session.commitConfiguration()

        if !session.isRunning {
            session.startRunning()
        }
        DispatchQueue.main.async { self.cameraAvailable = true }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastFrameBuffer = pixelBuffer

        frameCounter += 1
        if frameCounter % 2 != 0 { return } // ~15fps pose inference for smooth battery usage

        let request = VNDetectHumanBodyPoseRequest()
        let orientation: CGImagePropertyOrientation = isUsingFrontCamera ? .leftMirrored : .right
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: orientation, options: [:])
        try? handler.perform([request])

        guard let obs = request.results?.first,
              let recognized = try? obs.recognizedPoints(.all) else {
            DispatchQueue.main.async {
                self.normalizedJoints = [:]
            }
            return
        }

        var pts: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
        for (name, point) in recognized where point.confidence > 0.3 {
            pts[name] = point.location
        }

        let (angleStr, feedback, good) = evaluatePose(pts: pts, exercise: selectedExercise)
        DispatchQueue.main.async {
            self.normalizedJoints = pts
            self.liveAngleText = angleStr
            self.liveFeedback = feedback
            self.isGoodForm = good
        }
    }

    private func angleDeg(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Double {
        let v1 = CGVector(dx: a.x - b.x, dy: a.y - b.y)
        let v2 = CGVector(dx: c.x - b.x, dy: c.y - b.y)
        let dot = v1.dx * v2.dx + v1.dy * v2.dy
        let mag = hypot(v1.dx, v1.dy) * hypot(v2.dx, v2.dy)
        guard mag > 0.0001 else { return 0 }
        let cosVal = max(-1.0, min(1.0, dot / mag))
        return acos(cosVal) * 180.0 / .pi
    }

    private func evaluatePose(pts: [VNHumanBodyPoseObservation.JointName: CGPoint], exercise: FormExerciseType) -> (String, String, Bool) {
        switch exercise {
        case .squat:
            if let hip = pts[.leftHip] ?? pts[.rightHip],
               let knee = pts[.leftKnee] ?? pts[.rightKnee],
               let ankle = pts[.leftAnkle] ?? pts[.rightAnkle] {
                let kneeAngle = Int(round(angleDeg(hip, knee, ankle)))
                if kneeAngle <= 95 {
                    return ("膝角 \(kneeAngle)°", "下蹲深度达标！保持核心收紧蹬起", true)
                } else if kneeAngle <= 125 {
                    return ("膝角 \(kneeAngle)°", "继续控制离心下蹲至大腿平行地面", true)
                } else {
                    return ("膝角 \(kneeAngle)°", "准备姿态稳定，屈髋屈膝同步下蹲", true)
                }
            }
            return ("--°", "请退后一步，让髋、膝、踝完整入镜（侧面最佳）", false)

        case .deadlift:
            if let shoulder = pts[.leftShoulder] ?? pts[.rightShoulder],
               let hip = pts[.leftHip] ?? pts[.rightHip],
               let knee = pts[.leftKnee] ?? pts[.rightKnee] {
                let hipAngle = Int(round(angleDeg(shoulder, hip, knee)))
                if hipAngle < 110 {
                    return ("髋角 \(hipAngle)°", "髋铰链充分！保持腰背挺直切勿圆背", true)
                }
                return ("髋角 \(hipAngle)°", "臀部向后推，膝盖微屈锁死角度", true)
            }
            return ("--°", "建议侧面拍摄，让肩、髋、膝完整入镜", false)

        case .bench, .overheadPress, .latPulldown:
            if let shoulder = pts[.rightShoulder] ?? pts[.leftShoulder],
               let elbow = pts[.rightElbow] ?? pts[.leftElbow],
               let wrist = pts[.rightWrist] ?? pts[.leftWrist] {
                let elbowAngle = Int(round(angleDeg(shoulder, elbow, wrist)))
                if let ls = pts[.leftShoulder], let rs = pts[.rightShoulder] {
                    let tilt = abs(ls.y - rs.y)
                    if tilt > 0.08 {
                        return ("肘角 \(elbowAngle)°", "注意双肩高度不对称，沉肩保持平衡", false)
                    }
                }
                return ("肘角 \(elbowAngle)°", "双肩稳定，离心慢放 2–3 秒控制张力", true)
            }
            return ("--°", "请让肩、肘、腕进入镜头画面", false)

        case .lateralRaise:
            if let hip = pts[.rightHip] ?? pts[.leftHip],
               let shoulder = pts[.rightShoulder] ?? pts[.leftShoulder],
               let elbow = pts[.rightElbow] ?? pts[.leftElbow] {
                let shoulderAngle = Int(round(angleDeg(hip, shoulder, elbow)))
                if shoulderAngle > 100 {
                    return ("肩角 \(shoulderAngle)°", "抬得略高，容易斜方肌代偿，与肩平即可", false)
                } else if shoulderAngle >= 75 {
                    return ("肩角 \(shoulderAngle)°", "顶峰高度理想！停顿 0.5 秒慢放", true)
                }
                return ("肩角 \(shoulderAngle)°", "沉肩向两侧远处甩起哑铃", true)
            }
            return ("--°", "请正面入镜，展示双肩与手臂", false)
        }
    }
}

// MARK: - AI Deep Form Critique (Gemini Vision)
final class FormVisionCoach {
    static let shared = FormVisionCoach()
    private init() {}

    func critique(image: UIImage, exercise: FormExerciseType) async throws -> FormCritiqueResult {
        let key = FoodVisionAnalyzer.shared.apiKey
        guard !key.isEmpty else { throw FoodVisionError.missingApiKey }
        guard let jpeg = image.jpegData(compressionQuality: 0.72) else {
            throw FoodVisionError.invalidImage
        }

        let model = FoodVisionAnalyzer.shared.modelName
        let urlStr = "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent?key=\(key)"
        guard let url = URL(string: urlStr) else { throw FoodVisionError.apiError("无效 API 地址") }

        let prompt = """
        你是一位资深自然健美与运动康复教练（推崇谭成义体系：动作质量大于重量、关节稳定、离心控制）。
        用户正在做「\(exercise.rawValue)」。请仔细观察照片中的身体姿态（脊柱中立、肩胛稳定、肘/膝轨迹、对称性等），只返回严格 JSON，不要包含 Markdown 代码块：
        {"score":85,"summary":"一句话总体评价","goodPoints":["做得好的点1","做得好的点2"],"corrections":["具体可立刻调整的纠错点1","纠错点2"],"safetyTip":"一句防受伤提示"}
        """

        let body: [String: Any] = [
            "contents": [[
                "parts": [
                    ["text": prompt],
                    ["inline_data": ["mime_type": "image/jpeg", "data": jpeg.base64EncodedString()]]
                ]
            ]],
            "generationConfig": [
                "responseMimeType": "application/json",
                "temperature": 0.25
            ]
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        req.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            let errBody = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw FoodVisionError.apiError(String(errBody.prefix(160)))
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let rawText = parts.first?["text"] as? String else {
            throw FoodVisionError.parseFailed
        }

        let cleaned = rawText
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let resultData = cleaned.data(using: .utf8),
              let parsed = try? JSONDecoder().decode(FormCritiqueResult.self, from: resultData) else {
            throw FoodVisionError.parseFailed
        }
        return parsed
    }
}
