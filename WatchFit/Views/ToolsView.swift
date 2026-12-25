import SwiftUI
import UniformTypeIdentifiers

struct JSONBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct ToolsView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var healthManager: HealthKitManager

    @State private var showExporter = false
    @State private var showImporter = false
    @State private var exportDoc: JSONBackupDocument? = nil
    @State private var backupStatus: String = ""
    @State private var geminiKey: String = FoodVisionAnalyzer.shared.apiKey
    @State private var geminiModel: String = FoodVisionAnalyzer.shared.modelName

    private var maxHR: Int { Int(round(208.0 - 0.7 * Double(store.profile.age))) }
    private var restingHR: Int {
        Int(round(store.recentBaseline(for: \.restingHR, excluding: "") ?? 56))
    }

    private let shortcutTemplate = "watchfit://sync?active=610&rhr=54&hrv=68&sleep=7.5&weight=72.0"

    var body: some View {
        NavigationStack {
            Form {
                Section("Apple 健康 (HealthKit)") {
                    HStack {
                        Text("同步状态")
                        Spacer()
                        Text(healthManager.lastSyncStatus)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Button("重新授权并同步最近 30 天数据") {
                        Task { await healthManager.requestAndSync(into: store, days: 30) }
                    }
                    Button("加载 30 天演示数据（三分化 + 健康）") {
                        store.loadDemoData()
                        backupStatus = "已加载 30 天演示数据"
                    }
                    .foregroundColor(.cyan)
                }

                Section("AI 拍照识别热量设置 (Gemini Vision)") {
                    SecureField("输入 Gemini API Key", text: $geminiKey)
                    TextField("模型（默认 gemini-2.5-flash）", text: $geminiModel)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Button("保存 AI 识别配置") {
                        FoodVisionAnalyzer.shared.apiKey = geminiKey
                        FoodVisionAnalyzer.shared.modelName = geminiModel.isEmpty ? "gemini-2.5-flash" : geminiModel
                        backupStatus = "已保存 AI 拍照识别配置"
                    }
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                }

                Section("iPhone 快捷指令同步（免费侧载兜底）") {
                    Text("若用免费 Apple ID 侧载导致 HealthKit 受限，可在 iPhone「快捷指令」读取当日健康样本并打开下方 URL 一键同步：")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(shortcutTemplate)
                        .font(.caption2.monospaced())
                        .foregroundColor(.cyan)
                    Button("复制快捷指令 URL 模板") {
                        UIPasteboard.general.string = shortcutTemplate
                        backupStatus = "已复制 watchfit:// URL 模板"
                    }
                }

                Section("数据备份与恢复（侧载防丢）") {
                    Button("导出 JSON 备份到「文件 / iCloud」") {
                        if let data = store.exportPayloadData() {
                            exportDoc = JSONBackupDocument(data: data)
                            showExporter = true
                        }
                    }
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))

                    Button("从 JSON 备份文件恢复") {
                        showImporter = true
                    }
                    .foregroundColor(.cyan)

                    if !backupStatus.isEmpty {
                        Text(backupStatus).font(.caption).foregroundColor(.secondary)
                    }
                }

                Section("身体参数与营养目标") {
                    Toggle("性别：\(store.profile.isMale ? "男" : "女")", isOn: $store.profile.isMale)
                    Stepper("年龄：\(store.profile.age) 岁", value: $store.profile.age, in: 14...80)
                    Stepper("饮水目标：\(store.profile.waterTargetMl) ml", value: $store.profile.waterTargetMl, in: 1500...4500, step: 250)
                    HStack {
                        Text("身高 (cm)")
                        Spacer()
                        TextField("", value: $store.profile.heightCm, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("体重 (kg)")
                        Spacer()
                        TextField("", value: $store.profile.weightKg, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Picker("目标", selection: $store.profile.goal) {
                        ForEach(FitnessGoal.allCases) { g in Text(g.rawValue).tag(g) }
                    }

                    Button("按参数自动重算 BMR 与三大营养素") {
                        store.profile.recalculateTargets()
                        store.save()
                        backupStatus = "已更新 BMR 与营养素目标"
                    }
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))

                    HStack { Text("基础代谢 BMR"); Spacer(); Text("\(Int(store.profile.bmr)) kcal").foregroundColor(.secondary) }
                    HStack { Text("蛋白 / 碳水 / 脂肪"); Spacer(); Text("\(Int(store.profile.proteinTarget))g / \(Int(store.profile.carbsTarget))g / \(Int(store.profile.fatTarget))g").foregroundColor(.secondary) }
                }

                Section("Apple Watch S7 心率区间（最大 \(maxHR) · 静息 \(restingHR)）") {
                    zoneRow("Zone 1 · 积极恢复", 0.5, 0.6, .gray)
                    zoneRow("Zone 2 · 有氧燃脂", 0.6, 0.7, .cyan)
                    zoneRow("Zone 3 · 有氧节奏", 0.7, 0.8, Color(red: 0.57, green: 0.91, blue: 0.16))
                    zoneRow("Zone 4 · 乳酸阈值", 0.8, 0.9, .orange)
                    zoneRow("Zone 5 · 最大摄氧", 0.9, 1.0, Color(red: 0.98, green: 0.07, blue: 0.31))
                }
            }
            .navigationTitle("我的与工具")
            .onChange(of: store.profile.age) { _ in store.save() }
            .onChange(of: store.profile.goal) { _ in store.save() }
            .onChange(of: store.profile.waterTargetMl) { _ in store.save() }
            .fileExporter(
                isPresented: $showExporter,
                document: exportDoc,
                contentType: .json,
                defaultFilename: "WatchFit-Backup-\(DateKey.string())"
            ) { result in
                switch result {
                case .success: backupStatus = "备份已导出成功"
                case .failure(let err): backupStatus = "导出失败：\(err.localizedDescription)"
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    if let data = try? Data(contentsOf: url), store.importPayloadData(data) {
                        backupStatus = "备份恢复成功！"
                    } else {
                        backupStatus = "备份文件格式无效"
                    }
                case .failure(let err):
                    backupStatus = "导入失败：\(err.localizedDescription)"
                }
            }
        }
    }

    private func zoneRow(_ title: String, _ lo: Double, _ hi: Double, _ color: Color) -> some View {
        let hrr = Double(max(60, maxHR - restingHR))
        let lowBpm = Int(round(Double(restingHR) + hrr * lo))
        let highBpm = Int(round(Double(restingHR) + hrr * hi))
        return HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(title).font(.subheadline)
            Spacer()
            Text("\(lowBpm)–\(highBpm) bpm").font(.subheadline.bold()).monospacedDigit()
        }
    }
}
