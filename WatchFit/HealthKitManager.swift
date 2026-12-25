import Foundation
import HealthKit

@MainActor
final class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()

    @Published var isAvailable: Bool = HKHealthStore.isHealthDataAvailable()
    @Published var isAuthorized: Bool = false
    @Published var isSyncing: Bool = false
    @Published var lastSyncStatus: String = "尚未同步"

    private var readTypes: Set<HKObjectType> {
        var types = Set<HKObjectType>()
        if let active = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(active) }
        if let rhr = HKObjectType.quantityType(forIdentifier: .restingHeartRate) { types.insert(rhr) }
        if let hrv = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN) { types.insert(hrv) }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        if let weight = HKObjectType.quantityType(forIdentifier: .bodyMass) { types.insert(weight) }
        types.insert(HKObjectType.workoutType())
        return types
    }

    private var writeTypes: Set<HKSampleType> {
        [HKObjectType.workoutType()]
    }

    func requestAndSync(into store: AppStore, days: Int = 30) async {
        guard isAvailable else {
            lastSyncStatus = "当前设备不支持 HealthKit"
            return
        }
        isSyncing = true
        defer { isSyncing = false }

        do {
            try await healthStore.requestAuthorization(toShare: writeTypes, read: readTypes)
            isAuthorized = true
            await syncLastDays(days, into: store)
        } catch {
            lastSyncStatus = "授权失败：\(error.localizedDescription)"
        }
    }

    func syncLastDays(_ days: Int = 30, into store: AppStore) async {
        guard isAvailable else { return }
        isSyncing = true
        defer { isSyncing = false }

        let calendar = Calendar.current
        let endDate = Date()
        guard let startDate = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: endDate)) else {
            return
        }

        async let activeMap = fetchDailySum(.activeEnergyBurned, unit: .kilocalorie(), start: startDate, end: endDate)
        async let rhrMap = fetchDailyAverage(.restingHeartRate, unit: HKUnit.count().unitDivided(by: .minute()), start: startDate, end: endDate)
        async let hrvMap = fetchDailyAverage(.heartRateVariabilitySDNN, unit: .secondUnit(with: .milli), start: startDate, end: endDate)
        async let sleepMap = fetchDailySleepDetails(start: startDate, end: endDate)
        async let weightMap = fetchDailyAverage(.bodyMass, unit: .gramUnit(with: .kilo), start: startDate, end: endDate)
        async let workouts = fetchRecentWorkouts(start: startDate, end: endDate)

        let (a, r, h, s, bw, w) = await (activeMap, rhrMap, hrvMap, sleepMap, weightMap, workouts)

        let allKeys = Set(a.keys).union(r.keys).union(h.keys).union(s.keys).union(bw.keys)
        for key in allKeys {
            var metric = store.dailyMetrics[key] ?? DailyHealthMetric(dateKey: key)
            if let val = a[key] { metric.activeKcal = round(val) }
            if let val = r[key] { metric.restingHR = round(val) }
            if let val = h[key] { metric.hrvMs = round(val) }
            if let sleep = s[key] {
                metric.sleepHours = sleep.totalHours
                metric.sleepDeepHours = sleep.deepHours
                metric.sleepCoreHours = sleep.coreHours
                metric.sleepRemHours = sleep.remHours
                metric.sleepAwakeHours = sleep.awakeHours
                metric.bedtimeString = sleep.bedtime
                metric.wakeTimeString = sleep.wakeTime
            }
            if let val = bw[key] { metric.bodyWeightKg = (val * 10).rounded() / 10 }
            store.dailyMetrics[key] = metric
        }

        if !w.isEmpty {
            store.watchWorkouts = w
        }
        store.save()

        let tf = DateFormatter()
        tf.dateFormat = "HH:mm"
        lastSyncStatus = "已同步 \(allKeys.count) 天数据（\(tf.string(from: Date()))）"
    }

    /// Save a completed strength workout session into Apple Health
    func saveStrengthWorkout(start: Date, durationMinutes: Int, estimatedKcal: Double) async {
        guard isAvailable, isAuthorized else { return }
        let end = start.addingTimeInterval(TimeInterval(max(1, durationMinutes) * 60))
        let energy = HKQuantity(unit: .kilocalorie(), doubleValue: max(30, estimatedKcal))
        let workout = HKWorkout(
            activityType: .traditionalStrengthTraining,
            start: start,
            end: end,
            duration: end.timeIntervalSince(start),
            totalEnergyBurned: energy,
            totalDistance: nil,
            metadata: [HKMetadataKeyWorkoutBrandName: "WatchFit"]
        )
        _ = try? await healthStore.save(workout)
    }

    // MARK: - Private HealthKit Queries

    private func fetchDailySum(_ id: HKQuantityTypeIdentifier, unit: HKUnit, start: Date, end: Date) async -> [String: Double] {
        guard let qType = HKObjectType.quantityType(forIdentifier: id) else { return [:] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let anchor = Calendar.current.startOfDay(for: end)
        let interval = DateComponents(day: 1)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: qType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: anchor,
                intervalComponents: interval
            )
            query.initialResultsHandler = { _, results, _ in
                var map: [String: Double] = [:]
                results?.enumerateStatistics(from: start, to: end) { stats, _ in
                    if let sum = stats.sumQuantity()?.doubleValue(for: unit), sum > 0 {
                        map[DateKey.string(from: stats.startDate)] = sum
                    }
                }
                continuation.resume(returning: map)
            }
            healthStore.execute(query)
        }
    }

    private func fetchDailyAverage(_ id: HKQuantityTypeIdentifier, unit: HKUnit, start: Date, end: Date) async -> [String: Double] {
        guard let qType = HKObjectType.quantityType(forIdentifier: id) else { return [:] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let anchor = Calendar.current.startOfDay(for: end)
        let interval = DateComponents(day: 1)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: qType,
                quantitySamplePredicate: predicate,
                options: .discreteAverage,
                anchorDate: anchor,
                intervalComponents: interval
            )
            query.initialResultsHandler = { _, results, _ in
                var map: [String: Double] = [:]
                results?.enumerateStatistics(from: start, to: end) { stats, _ in
                    if let avg = stats.averageQuantity()?.doubleValue(for: unit), avg > 0 {
                        map[DateKey.string(from: stats.startDate)] = avg
                    }
                }
                continuation.resume(returning: map)
            }
            healthStore.execute(query)
        }
    }

    private struct SleepSummary {
        var totalHours: Double
        var deepHours: Double
        var coreHours: Double
        var remHours: Double
        var awakeHours: Double
        var bedtime: String
        var wakeTime: String
    }

    private static func mergeDurationHours(_ intervals: [(TimeInterval, TimeInterval)]) -> Double {
        guard !intervals.isEmpty else { return 0 }
        let sorted = intervals.sorted { $0.0 < $1.0 }
        var totalSec: TimeInterval = 0
        var curStart = sorted[0].0
        var curEnd = sorted[0].1
        for pair in sorted.dropFirst() {
            if pair.0 <= curEnd {
                curEnd = max(curEnd, pair.1)
            } else {
                totalSec += (curEnd - curStart)
                curStart = pair.0
                curEnd = pair.1
            }
        }
        totalSec += (curEnd - curStart)
        return ((totalSec / 3600.0) * 100).rounded() / 100
    }

    private func fetchDailySleepDetails(start: Date, end: Date) async -> [String: SleepSummary] {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return [:] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sort]) { _, samples, _ in
                struct Bucket {
                    var asleep: [(TimeInterval, TimeInterval)] = []
                    var deep: [(TimeInterval, TimeInterval)] = []
                    var core: [(TimeInterval, TimeInterval)] = []
                    var rem: [(TimeInterval, TimeInterval)] = []
                    var awake: [(TimeInterval, TimeInterval)] = []
                    var earliestStart: Date? = nil
                    var latestEnd: Date? = nil
                }

                var buckets: [String: Bucket] = [:]
                let catSamples = (samples as? [HKCategorySample]) ?? []
                for sample in catSamples {
                    let v = sample.value
                    let wakeKey = DateKey.string(from: sample.endDate)
                    let span = (sample.startDate.timeIntervalSince1970, sample.endDate.timeIntervalSince1970)
                    var b = buckets[wakeKey] ?? Bucket()

                    if #available(iOS 16.0, *) {
                        if v == HKCategoryValueSleepAnalysis.asleepDeep.rawValue {
                            b.deep.append(span); b.asleep.append(span)
                        } else if v == HKCategoryValueSleepAnalysis.asleepCore.rawValue {
                            b.core.append(span); b.asleep.append(span)
                        } else if v == HKCategoryValueSleepAnalysis.asleepREM.rawValue {
                            b.rem.append(span); b.asleep.append(span)
                        } else if v == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue {
                            b.asleep.append(span)
                        } else if v == HKCategoryValueSleepAnalysis.awake.rawValue {
                            b.awake.append(span)
                        } else {
                            continue
                        }
                    } else {
                        if v == HKCategoryValueSleepAnalysis.asleep.rawValue {
                            b.asleep.append(span)
                        } else if v == HKCategoryValueSleepAnalysis.awake.rawValue {
                            b.awake.append(span)
                        } else {
                            continue
                        }
                    }

                    if b.earliestStart == nil || sample.startDate < b.earliestStart! { b.earliestStart = sample.startDate }
                    if b.latestEnd == nil || sample.endDate > b.latestEnd! { b.latestEnd = sample.endDate }
                    buckets[wakeKey] = b
                }

                let tf = DateFormatter()
                tf.dateFormat = "HH:mm"

                var result: [String: SleepSummary] = [:]
                for (key, b) in buckets {
                    let total = Self.mergeDurationHours(b.asleep)
                    guard total > 0 else { continue }
                    let deep = Self.mergeDurationHours(b.deep)
                    let rem = Self.mergeDurationHours(b.rem)
                    let core = b.core.isEmpty ? max(0, total - deep - rem) : Self.mergeDurationHours(b.core)
                    let awake = Self.mergeDurationHours(b.awake)
                    result[key] = SleepSummary(
                        totalHours: (total * 10).rounded() / 10,
                        deepHours: (deep * 10).rounded() / 10,
                        coreHours: (core * 10).rounded() / 10,
                        remHours: (rem * 10).rounded() / 10,
                        awakeHours: (awake * 10).rounded() / 10,
                        bedtime: b.earliestStart.map { tf.string(from: $0) } ?? "--:--",
                        wakeTime: b.latestEnd.map { tf.string(from: $0) } ?? "--:--"
                    )
                }
                continuation.resume(returning: result)
            }
            healthStore.execute(query)
        }
    }

    private func fetchRecentWorkouts(start: Date, end: Date) async -> [WatchWorkoutRecord] {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: 40, sortDescriptors: [sort]) { _, samples, _ in
                let tf = DateFormatter()
                tf.dateFormat = "HH:mm"
                let workouts = (samples as? [HKWorkout]) ?? []
                let mapped = workouts.map { w -> WatchWorkoutRecord in
                    let kcal = Int(round(w.totalEnergyBurned?.doubleValue(for: .kilocalorie()) ?? 0))
                    return WatchWorkoutRecord(
                        dateKey: DateKey.string(from: w.startDate),
                        timeString: tf.string(from: w.startDate),
                        activityName: Self.workoutTitle(w.workoutActivityType),
                        durationMinutes: max(1, Int(round(w.duration / 60))),
                        calories: kcal
                    )
                }
                continuation.resume(returning: mapped)
            }
            healthStore.execute(query)
        }
    }

    private static func workoutTitle(_ type: HKWorkoutActivityType) -> String {
        switch type {
        case .running: return "跑步"
        case .traditionalStrengthTraining: return "力量训练"
        case .functionalStrengthTraining: return "功能性力量"
        case .highIntensityIntervalTraining: return "HIIT 间歇"
        case .cycling: return "骑行"
        case .swimming: return "游泳"
        case .walking: return "健走"
        case .coreTraining: return "核心训练"
        case .yoga: return "瑜伽/拉伸"
        case .rowing: return "划船机"
        case .jumpRope: return "跳绳"
        default: return "体能训练"
        }
    }
}
