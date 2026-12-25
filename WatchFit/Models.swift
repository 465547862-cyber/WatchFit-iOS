import Foundation

// MARK: - Date Helper
enum DateKey {
    static let formatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        df.locale = Locale(identifier: "en_US_POSIX")
        return df
    }()

    static func string(from date: Date = Date()) -> String {
        formatter.string(from: date)
    }

    static func date(from key: String) -> Date {
        formatter.date(from: key) ?? Date()
    }

    static func shortLabel(from key: String) -> String {
        String(key.suffix(5))
    }
}

// MARK: - Apple Health Daily Metrics
struct DailyHealthMetric: Codable, Identifiable {
    var id: String { dateKey }
    var dateKey: String
    var activeKcal: Double?
    var restingHR: Double?
    var hrvMs: Double?
    var sleepHours: Double?
    var sleepDeepHours: Double?
    var sleepCoreHours: Double?
    var sleepRemHours: Double?
    var sleepAwakeHours: Double?
    var bedtimeString: String?
    var wakeTimeString: String?
    var bodyWeightKg: Double?
    var waterMl: Int?
    var takenSupplements: [String]?

    var sleepEfficiencyPct: Int? {
        guard let total = sleepHours, total > 0 else { return nil }
        let awake = sleepAwakeHours ?? 0
        return min(100, Int(round((total / (total + awake)) * 100)))
    }

    /// 0-100 sleep quality score based on duration, deep/REM ratio, and continuity
    var sleepScore: Int? {
        guard let total = sleepHours, total > 0 else { return nil }
        var score = 0.0
        // Duration (up to 55 pts, optimal 7.5-8.5h)
        score += min(55.0, (total / 7.5) * 55.0)
        // Deep sleep ratio (up to 20 pts, optimal >= 15%)
        let deepRatio = (sleepDeepHours ?? (total * 0.16)) / total
        score += min(20.0, (deepRatio / 0.16) * 20.0)
        // REM ratio (up to 15 pts, optimal >= 20%)
        let remRatio = (sleepRemHours ?? (total * 0.21)) / total
        score += min(15.0, (remRatio / 0.20) * 15.0)
        // Efficiency (up to 10 pts)
        let eff = Double(sleepEfficiencyPct ?? 92) / 100.0
        score += min(10.0, eff * 10.0)
        return min(99, max(20, Int(round(score))))
    }
}

struct WatchWorkoutRecord: Codable, Identifiable {
    var id: UUID = UUID()
    var dateKey: String
    var timeString: String
    var activityName: String
    var durationMinutes: Int
    var calories: Int
}

// MARK: - Xunji / Strong / Hevy Strength Training Models
enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest = "胸部"
    case back = "背部"
    case legs = "腿部"
    case shoulders = "肩部"
    case arms = "手臂"
    case core = "核心"
    case cardio = "有氧"

    var id: String { rawValue }

    /// Weekly recommended working sets for hypertrophy
    var weeklySetTarget: Int {
        switch self {
        case .chest, .back, .legs: return 14
        case .shoulders: return 12
        case .arms: return 10
        case .core: return 8
        case .cardio: return 4
        }
    }
}

enum SetKind: String, Codable, CaseIterable {
    case working = "正式"
    case warmup = "热身"
    case drop = "递减"

    var badgeText: String {
        switch self {
        case .working: return ""
        case .warmup: return "W"
        case .drop: return "D"
        }
    }

    var next: SetKind {
        switch self {
        case .working: return .warmup
        case .warmup: return .drop
        case .drop: return .working
        }
    }
}

struct ExerciseDefinition: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var muscleGroup: MuscleGroup
    var defaultRestSeconds: Int = 90
}

struct WorkoutSetEntry: Codable, Identifiable {
    var id: UUID = UUID()
    var weightKg: Double
    var reps: Int
    var isCompleted: Bool = false
    var kind: SetKind = .working
    var rpe: Double? = nil // 6.0 - 10.0

    var isWorkingCompleted: Bool {
        isCompleted && kind != .warmup
    }

    var volume: Double {
        isWorkingCompleted ? (weightKg * Double(reps)) : 0
    }

    /// Epley formula for estimated 1RM (excludes warmup sets)
    var estimated1RM: Double {
        guard isWorkingCompleted, reps > 0 else { return 0 }
        if reps == 1 { return weightKg }
        return weightKg * (1.0 + Double(reps) / 30.0)
    }
}

struct WorkoutExerciseLog: Codable, Identifiable {
    var id: UUID = UUID()
    var exerciseName: String
    var muscleGroup: MuscleGroup
    var restSeconds: Int
    var sets: [WorkoutSetEntry]
    var supersetTag: String? = nil // e.g. "A", "B"

    var totalVolume: Double {
        sets.reduce(0) { $0 + $1.volume }
    }

    var workingSetsCount: Int {
        sets.filter { $0.isWorkingCompleted }.count
    }

    var bestEstimated1RM: Double {
        sets.map { $0.estimated1RM }.max() ?? 0
    }

    var maxWeightKg: Double {
        sets.filter { $0.isWorkingCompleted }.map { $0.weightKg }.max() ?? 0
    }
}

struct WorkoutTemplate: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var subtitle: String
    var splitTag: String = "三分化"
    var warmupTips: String? = nil
    var exercises: [TemplateExerciseItem]
}

struct TemplateExerciseItem: Codable, Identifiable {
    var id: UUID = UUID()
    var exerciseName: String
    var muscleGroup: MuscleGroup
    var targetSets: Int
    var targetReps: Int
    var defaultWeightKg: Double
    var restSeconds: Int
}

struct CompletedWorkoutSession: Codable, Identifiable {
    var id: UUID = UUID()
    var dateKey: String
    var startedAt: Date
    var durationMinutes: Int
    var planName: String
    var exercises: [WorkoutExerciseLog]
    var notes: String = ""

    var totalVolume: Double {
        exercises.reduce(0) { $0 + $1.totalVolume }
    }

    var completedSetsCount: Int {
        exercises.reduce(0) { $0 + $1.workingSetsCount }
    }
}

struct ExerciseHistoryPoint: Identifiable {
    var id: String { dateKey + "-\(estimated1RM)" }
    var dateKey: String
    var bestWeightKg: Double
    var estimated1RM: Double
    var totalVolume: Double
}

// MARK: - Nutrition Models
enum MealCategory: String, Codable, CaseIterable, Identifiable {
    case breakfast = "早餐"
    case lunch = "午餐"
    case dinner = "晚餐"
    case snack = "加餐/练后"

    var id: String { rawValue }
}

struct FoodPreset: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
}

struct MealEntry: Codable, Identifiable {
    var id: UUID = UUID()
    var dateKey: String
    var category: MealCategory
    var name: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
}

// MARK: - User Profile & Goals
enum FitnessGoal: String, Codable, CaseIterable, Identifiable {
    case cut = "减脂 (缺口 400 kcal)"
    case maintain = "维持体重"
    case bulk = "增肌 (盈余 250 kcal)"

    var id: String { rawValue }

    var calorieAdjustment: Double {
        switch self {
        case .cut: return -400
        case .maintain: return 0
        case .bulk: return 250
        }
    }
}

struct UserProfile: Codable {
    var isMale: Bool = true
    var age: Int = 28
    var heightCm: Double = 175
    var weightKg: Double = 72
    var goal: FitnessGoal = .cut
    var bmr: Double = 1700
    var proteinTarget: Double = 145
    var carbsTarget: Double = 200
    var fatTarget: Double = 60
    var waterTargetMl: Int = 2500

    mutating func recalculateTargets() {
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(age) + (isMale ? 5 : -161)
        bmr = max(1100, round(base))
        let estTdee = bmr + 450
        let targetKcal = max(1300, estTdee + goal.calorieAdjustment)
        proteinTarget = round(weightKg * (goal == .cut ? 2.0 : 1.8))
        fatTarget = round(weightKg * 0.8)
        carbsTarget = max(80, round((targetKcal - proteinTarget * 4 - fatTarget * 9) / 4))
    }
}

struct BodyMeasurement: Codable, Identifiable {
    var id: UUID = UUID()
    var dateKey: String
    var waistCm: Double?
    var chestCm: Double?
    var armCm: Double?
    var thighCm: Double?
}

// MARK: - Persisted Root Payload
struct PersistedAppData: Codable {
    var profile: UserProfile = UserProfile()
    var dailyMetrics: [String: DailyHealthMetric] = [:]
    var watchWorkouts: [WatchWorkoutRecord] = []
    var mealEntries: [MealEntry] = []
    var templates: [WorkoutTemplate] = []
    var completedSessions: [CompletedWorkoutSession] = []
    var customExercises: [ExerciseDefinition] = []
    var exerciseNotes: [String: String] = [:]
    var supplementList: [String] = ["肌酸 5g", "蛋白粉", "鱼油", "维D3"]
    var bodyMeasurements: [BodyMeasurement] = []
}
