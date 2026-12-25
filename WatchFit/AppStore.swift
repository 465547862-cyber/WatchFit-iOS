import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var profile: UserProfile = UserProfile()
    @Published var dailyMetrics: [String: DailyHealthMetric] = [:]
    @Published var watchWorkouts: [WatchWorkoutRecord] = []
    @Published var mealEntries: [MealEntry] = []
    @Published var templates: [WorkoutTemplate] = []
    @Published var completedSessions: [CompletedWorkoutSession] = []
    @Published var customExercises: [ExerciseDefinition] = []
    @Published var exerciseNotes: [String: String] = [:]
    @Published var supplementList: [String] = ["肌酸 5g", "蛋白粉", "鱼油", "维D3"]
    @Published var bodyMeasurements: [BodyMeasurement] = []
    @Published var toastMessage: String? = nil

    // Active Live Workout Session (Xunji-style)
    @Published var activeSessionPlanName: String? = nil
    @Published var activeSessionStartedAt: Date? = nil
    @Published var activeExercises: [WorkoutExerciseLog] = []
    @Published var restSecondsRemaining: Int = 0
    @Published var isRestTimerRunning: Bool = false

    private var restTimer: Timer?
    private let saveURL: URL

    static let builtInExercises: [ExerciseDefinition] = [
        ExerciseDefinition(name: "杠铃平板卧推", muscleGroup: .chest, defaultRestSeconds: 120),
        ExerciseDefinition(name: "上斜哑铃卧推", muscleGroup: .chest, defaultRestSeconds: 90),
        ExerciseDefinition(name: "蝴蝶机夹胸", muscleGroup: .chest, defaultRestSeconds: 60),
        ExerciseDefinition(name: "双杠臂屈伸", muscleGroup: .chest, defaultRestSeconds: 90),
        ExerciseDefinition(name: "龙门架夹胸", muscleGroup: .chest, defaultRestSeconds: 60),
        ExerciseDefinition(name: "绳索夹胸(下胸)", muscleGroup: .chest, defaultRestSeconds: 60),
        ExerciseDefinition(name: "单手钢线下拉", muscleGroup: .back, defaultRestSeconds: 75),
        ExerciseDefinition(name: "引体向上", muscleGroup: .back, defaultRestSeconds: 120),
        ExerciseDefinition(name: "高位下拉", muscleGroup: .back, defaultRestSeconds: 90),
        ExerciseDefinition(name: "杠铃俯身划船", muscleGroup: .back, defaultRestSeconds: 120),
        ExerciseDefinition(name: "坐姿绳索划船", muscleGroup: .back, defaultRestSeconds: 90),
        ExerciseDefinition(name: "单臂哑铃划船", muscleGroup: .back, defaultRestSeconds: 75),
        ExerciseDefinition(name: "杠铃深蹲", muscleGroup: .legs, defaultRestSeconds: 150),
        ExerciseDefinition(name: "罗马尼亚硬拉", muscleGroup: .legs, defaultRestSeconds: 120),
        ExerciseDefinition(name: "倒蹬机腿举", muscleGroup: .legs, defaultRestSeconds: 90),
        ExerciseDefinition(name: "坐姿腿屈伸", muscleGroup: .legs, defaultRestSeconds: 60),
        ExerciseDefinition(name: "俯卧腿弯举", muscleGroup: .legs, defaultRestSeconds: 60),
        ExerciseDefinition(name: "保加利亚分腿蹲", muscleGroup: .legs, defaultRestSeconds: 90),
        ExerciseDefinition(name: "坐姿哑铃推举", muscleGroup: .shoulders, defaultRestSeconds: 90),
        ExerciseDefinition(name: "哑铃侧平举", muscleGroup: .shoulders, defaultRestSeconds: 60),
        ExerciseDefinition(name: "绳索面拉", muscleGroup: .shoulders, defaultRestSeconds: 60),
        ExerciseDefinition(name: "反向蝴蝶机飞鸟", muscleGroup: .shoulders, defaultRestSeconds: 60),
        ExerciseDefinition(name: "哑铃二头弯举", muscleGroup: .arms, defaultRestSeconds: 60),
        ExerciseDefinition(name: "牧师凳弯举", muscleGroup: .arms, defaultRestSeconds: 60),
        ExerciseDefinition(name: "绳索三头下压", muscleGroup: .arms, defaultRestSeconds: 60),
        ExerciseDefinition(name: "过头绳索臂屈伸", muscleGroup: .arms, defaultRestSeconds: 60),
        ExerciseDefinition(name: "悬垂举腿", muscleGroup: .core, defaultRestSeconds: 60),
        ExerciseDefinition(name: "绳索卷腹", muscleGroup: .core, defaultRestSeconds: 45)
    ]

    /// Tan Chengyi 3-Day Split (练3休1: 推/拉/腿) + Classic 3-Day Split (胸三头/背二头/腿肩)
    static let defaultTemplates: [WorkoutTemplate] = [
        WorkoutTemplate(
            name: "谭成义三分化 Day 1 · 推日",
            subtitle: "练3休1 · 胸 + 肩前中束 + 二头收尾（质量 > 重量）",
            splitTag: "谭成义三分化",
            warmupTips: "热身：弹力带绕肩 → 弹力带前后拉 → 龙门架轻重量虎口推激活胸肩",
            exercises: [
                TemplateExerciseItem(exerciseName: "蝴蝶机夹胸", muscleGroup: .chest, targetSets: 3, targetReps: 12, defaultWeightKg: 40, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "杠铃平板卧推", muscleGroup: .chest, targetSets: 4, targetReps: 8, defaultWeightKg: 60, restSeconds: 120),
                TemplateExerciseItem(exerciseName: "上斜哑铃卧推", muscleGroup: .chest, targetSets: 4, targetReps: 10, defaultWeightKg: 22.5, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "双杠臂屈伸", muscleGroup: .chest, targetSets: 3, targetReps: 10, defaultWeightKg: 0, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "绳索夹胸(下胸)", muscleGroup: .chest, targetSets: 3, targetReps: 12, defaultWeightKg: 15, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "坐姿哑铃推举", muscleGroup: .shoulders, targetSets: 3, targetReps: 10, defaultWeightKg: 17.5, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "哑铃侧平举", muscleGroup: .shoulders, targetSets: 4, targetReps: 15, defaultWeightKg: 7.5, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "哑铃二头弯举", muscleGroup: .arms, targetSets: 3, targetReps: 12, defaultWeightKg: 12.5, restSeconds: 60)
            ]
        ),
        WorkoutTemplate(
            name: "谭成义三分化 Day 2 · 拉日",
            subtitle: "练3休1 · 单侧激活背部 + 后束 + 二头（沉肩控制离心）",
            splitTag: "谭成义三分化",
            warmupTips: "热身：泡沫轴滚揉上背 → 弹力带肩袖外旋 → 核心激活",
            exercises: [
                TemplateExerciseItem(exerciseName: "单手钢线下拉", muscleGroup: .back, targetSets: 3, targetReps: 12, defaultWeightKg: 20, restSeconds: 75),
                TemplateExerciseItem(exerciseName: "高位下拉", muscleGroup: .back, targetSets: 4, targetReps: 10, defaultWeightKg: 55, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "坐姿绳索划船", muscleGroup: .back, targetSets: 4, targetReps: 12, defaultWeightKg: 50, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "单臂哑铃划船", muscleGroup: .back, targetSets: 3, targetReps: 12, defaultWeightKg: 22.5, restSeconds: 75),
                TemplateExerciseItem(exerciseName: "绳索面拉", muscleGroup: .shoulders, targetSets: 4, targetReps: 15, defaultWeightKg: 20, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "牧师凳弯举", muscleGroup: .arms, targetSets: 3, targetReps: 12, defaultWeightKg: 20, restSeconds: 60)
            ]
        ),
        WorkoutTemplate(
            name: "谭成义三分化 Day 3 · 腿臀日",
            subtitle: "练3休1 · 先复合后孤立 + 核心（下肢地基稳定）",
            splitTag: "谭成义三分化",
            warmupTips: "热身：踝关节活动度 → 髋外展/内收激活 → 空杆深蹲 2 组",
            exercises: [
                TemplateExerciseItem(exerciseName: "杠铃深蹲", muscleGroup: .legs, targetSets: 4, targetReps: 8, defaultWeightKg: 80, restSeconds: 150),
                TemplateExerciseItem(exerciseName: "罗马尼亚硬拉", muscleGroup: .legs, targetSets: 4, targetReps: 10, defaultWeightKg: 60, restSeconds: 120),
                TemplateExerciseItem(exerciseName: "倒蹬机腿举", muscleGroup: .legs, targetSets: 3, targetReps: 12, defaultWeightKg: 120, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "坐姿腿屈伸", muscleGroup: .legs, targetSets: 3, targetReps: 15, defaultWeightKg: 40, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "俯卧腿弯举", muscleGroup: .legs, targetSets: 3, targetReps: 15, defaultWeightKg: 35, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "悬垂举腿", muscleGroup: .core, targetSets: 3, targetReps: 12, defaultWeightKg: 0, restSeconds: 60)
            ]
        ),
        WorkoutTemplate(
            name: "经典三分化 A · 胸 + 三头",
            subtitle: "备用三分化 · 约 55 分钟",
            splitTag: "经典三分化",
            exercises: [
                TemplateExerciseItem(exerciseName: "杠铃平板卧推", muscleGroup: .chest, targetSets: 4, targetReps: 8, defaultWeightKg: 60, restSeconds: 120),
                TemplateExerciseItem(exerciseName: "上斜哑铃卧推", muscleGroup: .chest, targetSets: 4, targetReps: 10, defaultWeightKg: 22.5, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "蝴蝶机夹胸", muscleGroup: .chest, targetSets: 3, targetReps: 12, defaultWeightKg: 45, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "绳索三头下压", muscleGroup: .arms, targetSets: 4, targetReps: 12, defaultWeightKg: 25, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "过头绳索臂屈伸", muscleGroup: .arms, targetSets: 3, targetReps: 12, defaultWeightKg: 20, restSeconds: 60)
            ]
        ),
        WorkoutTemplate(
            name: "经典三分化 B · 背 + 二头",
            subtitle: "备用三分化 · 约 55 分钟",
            splitTag: "经典三分化",
            exercises: [
                TemplateExerciseItem(exerciseName: "引体向上", muscleGroup: .back, targetSets: 4, targetReps: 8, defaultWeightKg: 70, restSeconds: 120),
                TemplateExerciseItem(exerciseName: "高位下拉", muscleGroup: .back, targetSets: 4, targetReps: 10, defaultWeightKg: 55, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "坐姿绳索划船", muscleGroup: .back, targetSets: 4, targetReps: 12, defaultWeightKg: 50, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "哑铃二头弯举", muscleGroup: .arms, targetSets: 4, targetReps: 12, defaultWeightKg: 12.5, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "牧师凳弯举", muscleGroup: .arms, targetSets: 3, targetReps: 12, defaultWeightKg: 20, restSeconds: 60)
            ]
        ),
        WorkoutTemplate(
            name: "经典三分化 C · 腿 + 肩",
            subtitle: "备用三分化 · 约 60 分钟",
            splitTag: "经典三分化",
            exercises: [
                TemplateExerciseItem(exerciseName: "杠铃深蹲", muscleGroup: .legs, targetSets: 4, targetReps: 8, defaultWeightKg: 80, restSeconds: 150),
                TemplateExerciseItem(exerciseName: "罗马尼亚硬拉", muscleGroup: .legs, targetSets: 4, targetReps: 10, defaultWeightKg: 60, restSeconds: 120),
                TemplateExerciseItem(exerciseName: "倒蹬机腿举", muscleGroup: .legs, targetSets: 3, targetReps: 12, defaultWeightKg: 120, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "坐姿哑铃推举", muscleGroup: .shoulders, targetSets: 4, targetReps: 10, defaultWeightKg: 17.5, restSeconds: 90),
                TemplateExerciseItem(exerciseName: "哑铃侧平举", muscleGroup: .shoulders, targetSets: 4, targetReps: 15, defaultWeightKg: 7.5, restSeconds: 60),
                TemplateExerciseItem(exerciseName: "绳索面拉", muscleGroup: .shoulders, targetSets: 3, targetReps: 15, defaultWeightKg: 20, restSeconds: 60)
            ]
        )
    ]

    static let foodPresets: [FoodPreset] = [
        FoodPreset(name: "鸡胸肉 150g", kcal: 195, protein: 36, carbs: 0, fat: 4),
        FoodPreset(name: "瘦牛肉 150g", kcal: 240, protein: 33, carbs: 0, fat: 11),
        FoodPreset(name: "水煮蛋 1个", kcal: 75, protein: 6.5, carbs: 0.6, fat: 5),
        FoodPreset(name: "乳清蛋白粉 1勺", kcal: 120, protein: 24, carbs: 3, fat: 1.5),
        FoodPreset(name: "白米饭 150g(熟)", kcal: 174, protein: 3.8, carbs: 38, fat: 0.4),
        FoodPreset(name: "燕麦片 50g(干)", kcal: 190, protein: 6.5, carbs: 33, fat: 3.5),
        FoodPreset(name: "全麦面包 2片", kcal: 170, protein: 7, carbs: 30, fat: 2.5),
        FoodPreset(name: "纯牛奶 250ml", kcal: 155, protein: 8, carbs: 12, fat: 8.5),
        FoodPreset(name: "无糖希腊酸奶 150g", kcal: 95, protein: 15, carbs: 5, fat: 1),
        FoodPreset(name: "三文鱼 150g", kcal: 305, protein: 30, carbs: 0, fat: 20),
        FoodPreset(name: "虾仁 150g", kcal: 145, protein: 31, carbs: 1, fat: 1.5),
        FoodPreset(name: "烤红薯 200g", kcal: 172, protein: 3, carbs: 40, fat: 0.2),
        FoodPreset(name: "香蕉 1根", kcal: 105, protein: 1.3, carbs: 27, fat: 0.3),
        FoodPreset(name: "西兰花 200g", kcal: 68, protein: 5.6, carbs: 13, fat: 0.7),
        FoodPreset(name: "无糖冰拿铁 1杯", kcal: 110, protein: 6, carbs: 9, fat: 5.5),
        FoodPreset(name: "轻食鸡肉沙拉 1份", kcal: 360, protein: 32, carbs: 28, fat: 12)
    ]

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.saveURL = docs.appendingPathComponent("watchfit_data_v1.json")
        load()
        if templates.isEmpty {
            templates = Self.defaultTemplates
        }
    }

    var allExercises: [ExerciseDefinition] {
        Self.builtInExercises + customExercises
    }

    // MARK: - Persistence & JSON Backup
    func exportPayloadData() -> Data? {
        let payload = PersistedAppData(
            profile: profile,
            dailyMetrics: dailyMetrics,
            watchWorkouts: watchWorkouts,
            mealEntries: mealEntries,
            templates: templates,
            completedSessions: completedSessions,
            customExercises: customExercises,
            exerciseNotes: exerciseNotes,
            supplementList: supplementList,
            bodyMeasurements: bodyMeasurements
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(payload)
    }

    func importPayloadData(_ data: Data) -> Bool {
        guard let decoded = try? JSONDecoder().decode(PersistedAppData.self, from: data) else {
            return false
        }
        profile = decoded.profile
        dailyMetrics = decoded.dailyMetrics
        watchWorkouts = decoded.watchWorkouts
        mealEntries = decoded.mealEntries
        templates = decoded.templates.isEmpty ? Self.defaultTemplates : decoded.templates
        completedSessions = decoded.completedSessions
        customExercises = decoded.customExercises
        exerciseNotes = decoded.exerciseNotes
        supplementList = decoded.supplementList.isEmpty ? ["肌酸 5g", "蛋白粉", "鱼油", "维D3"] : decoded.supplementList
        bodyMeasurements = decoded.bodyMeasurements
        save()
        return true
    }

    func save() {
        if let data = exportPayloadData() {
            try? data.write(to: saveURL, options: .atomic)
        }
    }

    func load() {
        guard let data = try? Data(contentsOf: saveURL) else { return }
        _ = importPayloadData(data)
    }

    // MARK: - Incoming URL Scheme (iOS Shortcuts Fallback for Free Sideload)
    /// Format: watchfit://sync?active=610&rhr=54&hrv=68&sleep=7.5&weight=71.8
    func handleIncomingURL(_ url: URL) {
        guard url.scheme?.lowercased() == "watchfit",
              let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let items = comps.queryItems else { return }

        let dict = Dictionary(uniqueKeysWithValues: items.compactMap { item -> (String, String)? in
            guard let v = item.value else { return nil }
            return (item.name.lowercased(), v)
        })

        let key = dict["date"] ?? DateKey.string()
        var metric = dailyMetrics[key] ?? DailyHealthMetric(dateKey: key)
        if let a = dict["active"], let v = Double(a) { metric.activeKcal = round(v) }
        if let r = dict["rhr"], let v = Double(r) { metric.restingHR = round(v) }
        if let h = dict["hrv"], let v = Double(h) { metric.hrvMs = round(v) }
        if let s = dict["sleep"], let v = Double(s) { metric.sleepHours = (v * 10).rounded() / 10 }
        if let w = dict["weight"], let v = Double(w) {
            metric.bodyWeightKg = (v * 10).rounded() / 10
            profile.weightKg = metric.bodyWeightKg ?? profile.weightKg
        }
        dailyMetrics[key] = metric
        save()
        toastMessage = "已通过快捷指令同步 \(key) 手表数据"
    }

    // MARK: - Water & Body Weight Quick Logging
    func addWater(_ ml: Int, for dateKey: String = DateKey.string()) {
        var metric = dailyMetrics[dateKey] ?? DailyHealthMetric(dateKey: dateKey)
        metric.waterMl = max(0, (metric.waterMl ?? 0) + ml)
        dailyMetrics[dateKey] = metric
        save()
    }

    func logBodyWeight(_ kg: Double, for dateKey: String = DateKey.string()) {
        var metric = dailyMetrics[dateKey] ?? DailyHealthMetric(dateKey: dateKey)
        metric.bodyWeightKg = (kg * 10).rounded() / 10
        dailyMetrics[dateKey] = metric
        profile.weightKg = metric.bodyWeightKg ?? profile.weightKg
        save()
    }

    func sevenDayWeightAverage(upTo dateKey: String = DateKey.string()) -> Double? {
        let vals = dailyMetrics.values
            .filter { $0.dateKey <= dateKey }
            .sorted { $0.dateKey > $1.dateKey }
            .prefix(7)
            .compactMap { $0.bodyWeightKg }
        guard !vals.isEmpty else { return nil }
        return vals.reduce(0, +) / Double(vals.count)
    }

    // MARK: - 3-Day Split Rotation Recommendation
    var recommendedNextTemplate: WorkoutTemplate? {
        let tan = templates.filter { $0.splitTag == "谭成义三分化" }
        let pool = tan.count >= 3 ? tan : templates
        guard !pool.isEmpty else { return nil }
        guard let lastSession = completedSessions.first else { return pool.first }
        if let idx = pool.firstIndex(where: { $0.name == lastSession.planName }) {
            return pool[(idx + 1) % pool.count]
        }
        return pool.first
    }

    /// Weekly working sets per muscle group (last 7 days)
    func weeklyMuscleSets() -> [(group: MuscleGroup, sets: Int, target: Int)] {
        let cal = Calendar.current
        let cutoff = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date())) ?? Date()
        let cutoffKey = DateKey.string(from: cutoff)

        var counts: [MuscleGroup: Int] = [:]
        for session in completedSessions where session.dateKey >= cutoffKey {
            for ex in session.exercises {
                counts[ex.muscleGroup, default: 0] += ex.workingSetsCount
            }
        }
        let mainGroups: [MuscleGroup] = [.chest, .back, .legs, .shoulders, .arms, .core]
        return mainGroups.map { ($0, counts[$0, default: 0], $0.weeklySetTarget) }
    }

    /// Exercise 1RM / Volume history for analytics
    func history(for exerciseName: String) -> [ExerciseHistoryPoint] {
        completedSessions.reversed().compactMap { session in
            guard let ex = session.exercises.first(where: { $0.exerciseName == exerciseName }),
                  ex.workingSetsCount > 0 else { return nil }
            return ExerciseHistoryPoint(
                dateKey: session.dateKey,
                bestWeightKg: ex.maxWeightKg,
                estimated1RM: ex.bestEstimated1RM,
                totalVolume: ex.totalVolume
            )
        }
    }

    /// Progressive overload nudge based on previous session
    func overloadSuggestion(for exerciseName: String) -> String? {
        for session in completedSessions {
            if let ex = session.exercises.first(where: { $0.exerciseName == exerciseName }) {
                let working = ex.sets.filter { $0.isWorkingCompleted }
                guard let best = working.max(by: { $0.volume < $1.volume }) else { continue }
                let avgRpe = working.compactMap { $0.rpe }
                if let lastRpe = avgRpe.last, lastRpe <= 8.0 {
                    return "上次 \(String(format: "%g", best.weightKg))kg×\(best.reps) (RPE \(String(format: "%g", lastRpe)))，建议今天尝试 +2.5kg"
                }
                return "上次最佳：\(String(format: "%g", best.weightKg))kg × \(best.reps) · 今日争取多做 1 次或 +2.5kg"
            }
        }
        return nil
    }

    // MARK: - Xunji Live Workout Session Control
    func startSession(from template: WorkoutTemplate) {
        activeSessionPlanName = template.name
        activeSessionStartedAt = Date()
        activeExercises = template.exercises.map { item in
            let lastBestWeight = lastLoggedWeight(for: item.exerciseName) ?? item.defaultWeightKg
            var sets: [WorkoutSetEntry] = [
                WorkoutSetEntry(weightKg: max(10, round((lastBestWeight * 0.6) / 2.5) * 2.5), reps: 10, isCompleted: false, kind: .warmup)
            ]
            sets.append(contentsOf: (0..<item.targetSets).map { _ in
                WorkoutSetEntry(weightKg: lastBestWeight, reps: item.targetReps, isCompleted: false, kind: .working)
            })
            return WorkoutExerciseLog(
                exerciseName: item.exerciseName,
                muscleGroup: item.muscleGroup,
                restSeconds: item.restSeconds,
                sets: sets
            )
        }
    }

    func startEmptySession(name: String = "自由力量训练") {
        activeSessionPlanName = name
        activeSessionStartedAt = Date()
        activeExercises = []
    }

    func addExerciseToActiveSession(_ def: ExerciseDefinition) {
        let w = lastLoggedWeight(for: def.name) ?? 20
        let log = WorkoutExerciseLog(
            exerciseName: def.name,
            muscleGroup: def.muscleGroup,
            restSeconds: def.defaultRestSeconds,
            sets: [
                WorkoutSetEntry(weightKg: w, reps: 10, kind: .working),
                WorkoutSetEntry(weightKg: w, reps: 10, kind: .working),
                WorkoutSetEntry(weightKg: w, reps: 10, kind: .working)
            ]
        )
        activeExercises.append(log)
    }

    func finishActiveSession(healthManager: HealthKitManager) {
        guard let name = activeSessionPlanName, let start = activeSessionStartedAt else { return }
        let mins = max(1, Int(round(Date().timeIntervalSince(start) / 60)))
        let session = CompletedWorkoutSession(
            dateKey: DateKey.string(from: start),
            startedAt: start,
            durationMinutes: mins,
            planName: name,
            exercises: activeExercises
        )
        completedSessions.insert(session, at: 0)
        stopRestTimer()
        activeSessionPlanName = nil
        activeSessionStartedAt = nil
        activeExercises = []
        save()

        let estKcal = Double(mins) * 5.8
        Task {
            await healthManager.saveStrengthWorkout(start: start, durationMinutes: mins, estimatedKcal: estKcal)
        }
    }

    func cancelActiveSession() {
        stopRestTimer()
        activeSessionPlanName = nil
        activeSessionStartedAt = nil
        activeExercises = []
    }

    func lastLoggedWeight(for exerciseName: String) -> Double? {
        for session in completedSessions {
            if let ex = session.exercises.first(where: { $0.exerciseName == exerciseName }),
               let set = ex.sets.first(where: { $0.isWorkingCompleted && $0.weightKg > 0 }) {
                return set.weightKg
            }
        }
        return nil
    }

    // MARK: - Copy Yesterday Meals
    func copyYesterdayMeals(to targetDate: Date) -> Int {
        guard let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: targetDate) else { return 0 }
        let yKey = DateKey.string(from: yesterday)
        let tKey = DateKey.string(from: targetDate)
        let yMeals = mealEntries.filter { $0.dateKey == yKey }
        guard !yMeals.isEmpty else { return 0 }
        let copied = yMeals.map {
            MealEntry(dateKey: tKey, category: $0.category, name: $0.name, kcal: $0.kcal, protein: $0.protein, carbs: $0.carbs, fat: $0.fat)
        }
        mealEntries.append(contentsOf: copied)
        save()
        return copied.count
    }

    // MARK: - Supplements, Notes, Measurements, Deload & Weekly Report
    func toggleSupplement(_ name: String, for dateKey: String = DateKey.string()) {
        var metric = dailyMetrics[dateKey] ?? DailyHealthMetric(dateKey: dateKey)
        var taken = metric.takenSupplements ?? []
        if let idx = taken.firstIndex(of: name) {
            taken.remove(at: idx)
        } else {
            taken.append(name)
        }
        metric.takenSupplements = taken
        dailyMetrics[dateKey] = metric
        save()
    }

    func isSupplementTaken(_ name: String, for dateKey: String = DateKey.string()) -> Bool {
        (dailyMetrics[dateKey]?.takenSupplements ?? []).contains(name)
    }

    func setExerciseNote(_ note: String, for exerciseName: String) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            exerciseNotes.removeValue(forKey: exerciseName)
        } else {
            exerciseNotes[exerciseName] = trimmed
        }
        save()
    }

    func addBodyMeasurement(waist: Double?, chest: Double?, arm: Double?, thigh: Double?, dateKey: String = DateKey.string()) {
        let m = BodyMeasurement(dateKey: dateKey, waistCm: waist, chestCm: chest, armCm: arm, thighCm: thigh)
        bodyMeasurements.insert(m, at: 0)
        save()
    }

    var deloadRecommendation: String? {
        let cal = Calendar.current
        let today = Date()
        let key28 = DateKey.string(from: cal.date(byAdding: .day, value: -27, to: today) ?? today)
        let recentCount = completedSessions.filter { $0.dateKey >= key28 }.count
        guard recentCount >= 12 else { return nil }

        let key7 = DateKey.string(from: cal.date(byAdding: .day, value: -6, to: today) ?? today)
        let last7Sleep = dailyMetrics.values.filter { $0.dateKey >= key7 }.compactMap { $0.sleepHours }
        let sleepDebt = last7Sleep.reduce(0.0) { $0 + ($1 - 7.5) }

        let todayKey = DateKey.string(from: today)
        let hrvNow = dailyMetrics[todayKey]?.hrvMs
        let hrvBase = recentBaseline(for: \.hrvMs, excluding: todayKey)
        let hrvDrop = (hrvNow != nil && hrvBase != nil && (hrvNow! - hrvBase!) <= -7)

        if sleepDebt <= -3.0 || hrvDrop || recentCount >= 18 {
            return "近 4 周已完成 \(recentCount) 练，结合恢复指标建议本周安排「减载周（Deload）」：主项降重 15–20% 或总组数减半。"
        }
        return nil
    }

    struct WeeklyReportSummary {
        var workoutsCount: Int
        var totalWorkingSets: Int
        var totalVolumeKg: Double
        var avgSleepHours: Double
        var avgActiveKcal: Double
        var topExerciseName: String
        var topExercise1RM: Double
    }

    func buildWeeklyReport() -> WeeklyReportSummary {
        let cal = Calendar.current
        let cutoff = DateKey.string(from: cal.date(byAdding: .day, value: -6, to: Date()) ?? Date())
        let weekSessions = completedSessions.filter { $0.dateKey >= cutoff }
        let totalVol = weekSessions.reduce(0.0) { $0 + $1.totalVolume }
        let totalSets = weekSessions.reduce(0) { $0 + $1.completedSetsCount }

        var bestName = "暂无"
        var best1RM = 0.0
        for s in weekSessions {
            for ex in s.exercises where ex.bestEstimated1RM > best1RM {
                best1RM = ex.bestEstimated1RM
                bestName = ex.exerciseName
            }
        }

        let weekMetrics = dailyMetrics.values.filter { $0.dateKey >= cutoff }
        let sleeps = weekMetrics.compactMap { $0.sleepHours }
        let actives = weekMetrics.compactMap { $0.activeKcal }
        let avgSleep = sleeps.isEmpty ? 0 : sleeps.reduce(0, +) / Double(sleeps.count)
        let avgActive = actives.isEmpty ? 0 : actives.reduce(0, +) / Double(actives.count)

        return WeeklyReportSummary(
            workoutsCount: weekSessions.count,
            totalWorkingSets: totalSets,
            totalVolumeKg: totalVol,
            avgSleepHours: avgSleep,
            avgActiveKcal: avgActive,
            topExerciseName: bestName,
            topExercise1RM: best1RM
        )
    }

    // MARK: - Rest Timer (with Dynamic Island / Lock Screen Live Activity)
    func startRestTimer(seconds: Int, exerciseName: String? = nil) {
        stopRestTimer()
        restSecondsRemaining = max(10, seconds)
        isRestTimerRunning = true

        let label = exerciseName ?? activeExercises.first?.exerciseName ?? (activeSessionPlanName ?? "组间休息")
        LiveActivityManager.shared.startOrUpdate(exerciseName: label, secondsRemaining: restSecondsRemaining)
        WatchConnectivityManager.shared.sendRestTimer(exerciseName: label, seconds: restSecondsRemaining)

        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.restSecondsRemaining > 1 {
                    self.restSecondsRemaining -= 1
                } else {
                    self.stopRestTimer()
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                }
            }
        }
    }

    func adjustRestTimer(by delta: Int) {
        restSecondsRemaining = max(0, restSecondsRemaining + delta)
        if restSecondsRemaining == 0 {
            stopRestTimer()
        } else {
            let label = activeExercises.first?.exerciseName ?? (activeSessionPlanName ?? "组间休息")
            LiveActivityManager.shared.startOrUpdate(exerciseName: label, secondsRemaining: restSecondsRemaining)
        }
    }

    func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        restSecondsRemaining = 0
        isRestTimerRunning = false
        LiveActivityManager.shared.endAll()
    }

    // MARK: - Nutrition & Readiness Helpers
    func nutritionTotals(for dateKey: String) -> (kcal: Double, p: Double, c: Double, f: Double) {
        let items = mealEntries.filter { $0.dateKey == dateKey }
        return items.reduce((0, 0, 0, 0)) { acc, item in
            (acc.0 + item.kcal, acc.1 + item.protein, acc.2 + item.carbs, acc.3 + item.fat)
        }
    }

    func recentBaseline(for keyPath: KeyPath<DailyHealthMetric, Double?>, excluding dateKey: String) -> Double? {
        let vals = dailyMetrics.values
            .filter { $0.dateKey != dateKey }
            .sorted { $0.dateKey > $1.dateKey }
            .prefix(14)
            .compactMap { $0[keyPath: keyPath] }
        guard !vals.isEmpty else { return nil }
        return vals.reduce(0, +) / Double(vals.count)
    }

    func readiness(for dateKey: String) -> (score: Int?, message: String) {
        guard let m = dailyMetrics[dateKey],
              (m.restingHR != nil || m.hrvMs != nil || m.sleepHours != nil) else {
            return (nil, "连接 Apple 健康或加载演示数据后，将结合静息心率、HRV 与睡眠评估今日恢复状态。")
        }

        var score = 76
        var notes: [String] = []
        if let sleep = m.sleepHours {
            if sleep >= 7.5 { score += 9; notes.append("睡眠充足") }
            else if sleep < 6.2 { score -= 14; notes.append("睡眠不足") }
        }
        if let hrv = m.hrvMs, let base = recentBaseline(for: \.hrvMs, excluding: dateKey) {
            if hrv - base >= 5 { score += 10; notes.append("HRV 高于基线") }
            else if hrv - base <= -8 { score -= 14; notes.append("HRV 偏低") }
        }
        if let rhr = m.restingHR, let base = recentBaseline(for: \.restingHR, excluding: dateKey) {
            if rhr - base <= -2 { score += 5 }
            else if rhr - base >= 4 { score -= 10; notes.append("静息心率偏高") }
        }

        score = min(99, max(25, score))
        let advice: String
        if score >= 82 {
            advice = "恢复极佳，今天三分化主项复合动作可以尝试冲击新重量 PR。"
        } else if score >= 65 {
            advice = "状态稳定，适合按三分化计划稳步推进容量，注意练后补足蛋白质。"
        } else {
            advice = "存在疲劳信号，建议今天减载（降低 15% 重量）或改为 Zone 2 恢复有氧。"
        }
        let prefix = notes.isEmpty ? "" : notes.joined(separator: "、") + "。"
        return (score, prefix + advice)
    }

    // MARK: - Demo Data Generator
    func loadDemoData() {
        let cal = Calendar.current
        let today = Date()
        for i in 0..<30 {
            guard let d = cal.date(byAdding: .day, value: -i, to: today) else { continue }
            let key = DateKey.string(from: d)
            let isRest = i % 4 == 2
            let wave = sin(Double(i) * 0.45)
            let weightTrend = 72.8 - Double(29 - i) * 0.04 + Double.random(in: -0.25...0.25)
            let sleepTotal = ((6.7 + wave * 0.6 + Double.random(in: 0...0.8)) * 10).rounded() / 10
            let deep = ((sleepTotal * Double.random(in: 0.14...0.21)) * 10).rounded() / 10
            let rem = ((sleepTotal * Double.random(in: 0.19...0.25)) * 10).rounded() / 10
            let core = max(2.0, ((sleepTotal - deep - rem) * 10).rounded() / 10)
            let awake = (Double.random(in: 0.2...0.5) * 10).rounded() / 10
            dailyMetrics[key] = DailyHealthMetric(
                dateKey: key,
                activeKcal: isRest ? Double(Int.random(in: 280...410)) : Double(Int.random(in: 520...790)),
                restingHR: round(54 - wave * 2 + Double.random(in: -1.5...1.5)),
                hrvMs: round(64 + wave * 9 + Double.random(in: -4...4)),
                sleepHours: sleepTotal,
                sleepDeepHours: deep,
                sleepCoreHours: core,
                sleepRemHours: rem,
                sleepAwakeHours: awake,
                bedtimeString: i % 3 == 0 ? "23:45" : "23:15",
                wakeTimeString: "07:00",
                bodyWeightKg: (weightTrend * 10).rounded() / 10,
                waterMl: i == 0 ? 1500 : Int.random(in: 1800...2700)
            )
        }

        let todayKey = DateKey.string(from: today)
        if mealEntries.filter({ $0.dateKey == todayKey }).isEmpty {
            mealEntries.append(contentsOf: [
                MealEntry(dateKey: todayKey, category: .breakfast, name: "燕麦片 50g + 水煮蛋 2个", kcal: 340, protein: 19.5, carbs: 34, fat: 13.5),
                MealEntry(dateKey: todayKey, category: .lunch, name: "鸡胸肉 150g + 白米饭 150g", kcal: 369, protein: 39.8, carbs: 38, fat: 4.4),
                MealEntry(dateKey: todayKey, category: .snack, name: "乳清蛋白粉 1勺 + 香蕉 1根", kcal: 225, protein: 25.3, carbs: 30, fat: 1.8)
            ])
        }

        if completedSessions.isEmpty {
            let sampleOffsets: [(Int, String, Double)] = [
                (14, "三分化 A · 胸 + 三头", 57.5),
                (12, "三分化 B · 背 + 二头", 55),
                (10, "三分化 C · 腿 + 肩", 75),
                (7,  "三分化 A · 胸 + 三头", 60),
                (5,  "三分化 B · 背 + 二头", 57.5),
                (3,  "三分化 C · 腿 + 肩", 80),
                (1,  "三分化 A · 胸 + 三头", 62.5)
            ]
            for (offset, plan, mainW) in sampleOffsets.reversed() {
                guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
                let exList: [WorkoutExerciseLog]
                if plan.contains("胸") {
                    exList = [
                        WorkoutExerciseLog(exerciseName: "杠铃平板卧推", muscleGroup: .chest, restSeconds: 120, sets: [
                            WorkoutSetEntry(weightKg: 40, reps: 10, isCompleted: true, kind: .warmup),
                            WorkoutSetEntry(weightKg: mainW, reps: 8, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: mainW, reps: 8, isCompleted: true, kind: .working, rpe: 8.5),
                            WorkoutSetEntry(weightKg: mainW, reps: 7, isCompleted: true, kind: .working, rpe: 9.0)
                        ]),
                        WorkoutExerciseLog(exerciseName: "绳索三头下压", muscleGroup: .arms, restSeconds: 60, sets: [
                            WorkoutSetEntry(weightKg: 25, reps: 12, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: 25, reps: 12, isCompleted: true, kind: .working, rpe: 8.5),
                            WorkoutSetEntry(weightKg: 25, reps: 11, isCompleted: true, kind: .working, rpe: 9.0)
                        ])
                    ]
                } else if plan.contains("背") {
                    exList = [
                        WorkoutExerciseLog(exerciseName: "高位下拉", muscleGroup: .back, restSeconds: 90, sets: [
                            WorkoutSetEntry(weightKg: mainW, reps: 10, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: mainW, reps: 10, isCompleted: true, kind: .working, rpe: 8.5),
                            WorkoutSetEntry(weightKg: mainW, reps: 9, isCompleted: true, kind: .working, rpe: 9.0)
                        ]),
                        WorkoutExerciseLog(exerciseName: "哑铃二头弯举", muscleGroup: .arms, restSeconds: 60, sets: [
                            WorkoutSetEntry(weightKg: 12.5, reps: 12, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: 12.5, reps: 12, isCompleted: true, kind: .working, rpe: 8.5)
                        ])
                    ]
                } else {
                    exList = [
                        WorkoutExerciseLog(exerciseName: "杠铃深蹲", muscleGroup: .legs, restSeconds: 150, sets: [
                            WorkoutSetEntry(weightKg: mainW, reps: 8, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: mainW, reps: 8, isCompleted: true, kind: .working, rpe: 8.5),
                            WorkoutSetEntry(weightKg: mainW, reps: 8, isCompleted: true, kind: .working, rpe: 9.0)
                        ]),
                        WorkoutExerciseLog(exerciseName: "哑铃侧平举", muscleGroup: .shoulders, restSeconds: 60, sets: [
                            WorkoutSetEntry(weightKg: 7.5, reps: 15, isCompleted: true, kind: .working, rpe: 8.0),
                            WorkoutSetEntry(weightKg: 7.5, reps: 15, isCompleted: true, kind: .working, rpe: 8.5),
                            WorkoutSetEntry(weightKg: 7.5, reps: 14, isCompleted: true, kind: .working, rpe: 9.0)
                        ])
                    ]
                }
                completedSessions.insert(CompletedWorkoutSession(
                    dateKey: DateKey.string(from: d),
                    startedAt: d,
                    durationMinutes: Int.random(in: 48...62),
                    planName: plan,
                    exercises: exList
                ), at: 0)
            }
        }
        save()
    }
}
