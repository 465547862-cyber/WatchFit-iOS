import Foundation
import UIKit

struct FoodVisionResult: Codable {
    var name: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var details: String?
}

enum FoodVisionError: LocalizedError {
    case missingApiKey
    case invalidImage
    case apiError(String)
    case parseFailed

    var errorDescription: String? {
        switch self {
        case .missingApiKey: return "请先在「我的 → AI 拍照识别设置」填入你的 Gemini API Key。"
        case .invalidImage: return "无法读取照片数据。"
        case .apiError(let msg): return "AI 接口返回错误：\(msg)"
        case .parseFailed: return "AI 返回内容解析失败，请换个清晰角度重试。"
        }
    }
}

final class FoodVisionAnalyzer {
    static let shared = FoodVisionAnalyzer()
    static let apiKeyDefaultsKey = "watchfit_gemini_api_key"
    static let modelDefaultsKey = "watchfit_gemini_model"

    private init() {}

    var apiKey: String {
        get { UserDefaults.standard.string(forKey: Self.apiKeyDefaultsKey) ?? "" }
        set { UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Self.apiKeyDefaultsKey) }
    }

    var modelName: String {
        get { UserDefaults.standard.string(forKey: Self.modelDefaultsKey) ?? "gemini-2.5-flash" }
        set { UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Self.modelDefaultsKey) }
    }

    /// Analyze a food photo using Gemini Vision API and return structured nutrition JSON
    func analyze(image: UIImage) async throws -> FoodVisionResult {
        let key = apiKey
        guard !key.isEmpty else { throw FoodVisionError.missingApiKey }
        guard let jpegData = resizedJPEGData(from: image, maxDimension: 1024) else {
            throw FoodVisionError.invalidImage
        }

        let base64 = jpegData.base64EncodedString()
        let urlStr = "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent?key=\(key)"
        guard let url = URL(string: urlStr) else {
            throw FoodVisionError.apiError("无效的 API 地址")
        }

        let prompt = """
        你是一名专业健身营养师。请识别照片中的食物并估算总热量和三大营养素（蛋白质、碳水、脂肪）。
        请只返回严格 JSON，不要包含任何 Markdown 代码块或多余文字，格式如下：
        {"name":"简短中文菜名(含估算份量)","kcal":450,"protein":35,"carbs":45,"fat":12,"details":"简要列出各食材估算克数"}
        """

        let body: [String: Any] = [
            "contents": [[
                "parts": [
                    ["text": prompt],
                    ["inline_data": [
                        "mime_type": "image/jpeg",
                        "data": base64
                    ]]
                ]
            ]],
            "generationConfig": [
                "responseMimeType": "application/json",
                "temperature": 0.2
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
              let parsed = try? JSONDecoder().decode(FoodVisionResult.self, from: resultData) else {
            throw FoodVisionError.parseFailed
        }
        return parsed
    }

    private func resizedJPEGData(from image: UIImage, maxDimension: CGFloat) -> Data? {
        let size = image.size
        let maxSide = max(size.width, size.height)
        if maxSide <= maxDimension {
            return image.jpegData(compressionQuality: 0.78)
        }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.78)
    }
}
