import SwiftUI
import Charts

struct HealthDashboardView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var healthManager: HealthKitManager

    @State private var rangeDays: Int = 30

    private var series: [DailyHealthMetric] {
        let cal = Calendar.current
        let today = Date()
        return (0..<rangeDays).reversed().compactMap { offset in
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = DateKey.string(from: d)
            return store.dailyMetrics[key] ?? DailyHealthMetric(dateKey: key)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("时间范围", selection: $rangeDays) {
                        Text("7天").tag(7)
                        Text("14天").tag(14)
                        Text("30天").tag(30)
                    }
                    .pickerStyle(.segmented)

                    // Chart 1: Body Weight Trend (MacroFactor / Mint style)
                    let weightPoints = series.filter { $0.bodyWeightKg != nil }
                    chartCard(title: "体重趋势 (kg)", accent: .orange) {
                        if weightPoints.isEmpty {
                            Text("在「概览」页记录晨起体重后，这里会生成体重变化曲线。")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.vertical, 24)
                        } else {
                            Chart(weightPoints) { item in
                                LineMark(
                                    x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                    y: .value("体重", item.bodyWeightKg ?? 0)
                                )
                                .foregroundStyle(.orange)
                                .interpolationMethod(.catmullRom)
                                PointMark(
                                    x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                    y: .value("体重", item.bodyWeightKg ?? 0)
                                )
                                .foregroundStyle(.orange)
                            }
                            .chartYScale(domain: .automatic(includesZero: false))
                            .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
                            .frame(height: 150)
                        }
                    }

                    // Chart 2: Active Calories
                    chartCard(title: "活动消耗趋势 (Active kcal)", accent: Color(red: 0.98, green: 0.07, blue: 0.31)) {
                        Chart(series) { item in
                            BarMark(
                                x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                y: .value("千卡", item.activeKcal ?? 0)
                            )
                            .foregroundStyle(Color(red: 0.98, green: 0.07, blue: 0.31))
                            .cornerRadius(4)

                            RuleMark(y: .value("目标", 500))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .foregroundStyle(.gray.opacity(0.6))
                        }
                        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
                        .frame(height: 170)
                    }

                    // Chart 3: HRV Trend
                    chartCard(title: "心率变异性 HRV (ms)", accent: .purple) {
                        Chart(series.filter { $0.hrvMs != nil }) { item in
                            LineMark(
                                x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                y: .value("HRV", item.hrvMs ?? 0)
                            )
                            .foregroundStyle(.purple)
                            .interpolationMethod(.catmullRom)
                            PointMark(
                                x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                y: .value("HRV", item.hrvMs ?? 0)
                            )
                            .foregroundStyle(.purple)
                        }
                        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
                        .frame(height: 160)
                    }

                    // Chart 4: Resting Heart Rate
                    chartCard(title: "静息心率趋势 (bpm)", accent: .pink) {
                        Chart(series.filter { $0.restingHR != nil }) { item in
                            LineMark(
                                x: .value("日期", DateKey.shortLabel(from: item.dateKey)),
                                y: .value("心率", item.restingHR ?? 0)
                            )
                            .foregroundStyle(.pink)
                            .interpolationMethod(.catmullRom)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
                        .frame(height: 150)
                    }

                    // Chart 5: Deep Sleep Analysis Card (AutoSleep / Apple Watch S7 Stages)
                    sleepAnalysisCard(series: series)

                    // Recent Apple Watch Workouts
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Apple Watch 体能训练记录").font(.headline)
                        if store.watchWorkouts.isEmpty {
                            Text("暂未同步到手表训练记录，请点击右上角同步 Apple 健康。")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(store.watchWorkouts.prefix(10)) { w in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(w.activityName).font(.subheadline.bold())
                                        Text("\(w.dateKey) \(w.timeString) · \(w.durationMinutes) 分钟")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Text("\(w.calories) kcal")
                                        .font(.subheadline.bold())
                                        .foregroundColor(Color(red: 0.98, green: 0.07, blue: 0.31))
                                }
                                .padding(10)
                                .background(Color(white: 0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("健康看板")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await healthManager.syncLastDays(30, into: store) }
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                }
            }
        }
    }

    private func chartCard<Content: View>(title: String, accent: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle().fill(accent).frame(width: 8, height: 8)
                Text(title).font(.headline)
            }
            content()
        }
        .padding(16)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func sleepAnalysisCard(series: [DailyHealthMetric]) -> some View {
        let latestSleep = series.reversed().first { ($0.sleepHours ?? 0) > 0 }
        let valid7 = series.suffix(7).compactMap { $0.sleepHours }
        let sleepDebt7 = valid7.isEmpty ? 0 : valid7.reduce(0) { $0 + ($1 - 7.5) }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle().fill(Color.indigo).frame(width: 8, height: 8)
                Text("Apple Watch 睡眠深度分析").font(.headline)
                Spacer()
                if let score = latestSleep?.sleepScore {
                    Text("睡眠 \(score) 分")
                        .font(.caption.bold())
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.indigo.opacity(0.25))
                        .foregroundColor(.cyan)
                        .clipShape(Capsule())
                }
            }

            if let latest = latestSleep, let total = latest.sleepHours {
                let deep = latest.sleepDeepHours ?? 0
                let core = latest.sleepCoreHours ?? max(0, total - deep)
                let rem = latest.sleepRemHours ?? 0
                let awake = latest.sleepAwakeHours ?? 0
                let sumAll = max(0.1, deep + core + rem + awake)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(String(format: "%.1f", total)) 小时")
                            .font(.title3.bold())
                            .foregroundColor(.cyan)
                        Text("就寝 \(latest.bedtimeString ?? "--") → 起床 \(latest.wakeTimeString ?? "--")")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("效率 \(latest.sleepEfficiencyPct ?? 0)%")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                        Text(sleepDebt7 >= 0 ? "近7天结余 +\(String(format: "%.1f", sleepDebt7))h" : "近7天睡眠债 \(String(format: "%.1f", sleepDebt7))h")
                            .font(.caption2)
                            .foregroundColor(sleepDebt7 >= -1.5 ? .green : .orange)
                    }
                }

                // Stage Proportion Bar
                GeometryReader { geo in
                    HStack(spacing: 2) {
                        Rectangle().fill(Color.indigo).frame(width: geo.size.width * CGFloat(deep / sumAll))
                        Rectangle().fill(Color.blue).frame(width: geo.size.width * CGFloat(core / sumAll))
                        Rectangle().fill(Color.cyan).frame(width: geo.size.width * CGFloat(rem / sumAll))
                        Rectangle().fill(Color.orange).frame(width: geo.size.width * CGFloat(awake / sumAll))
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 10)

                HStack {
                    stageLegend("深睡", deep, total, .indigo)
                    stageLegend("核心", core, total, .blue)
                    stageLegend("REM", rem, total, .cyan)
                    stageLegend("清醒", awake, total, .orange)
                }
            }

            // Stacked Bar Chart for Sleep Stages
            Chart {
                ForEach(series) { item in
                    let label = DateKey.shortLabel(from: item.dateKey)
                    BarMark(x: .value("日期", label), y: .value("小时", item.sleepDeepHours ?? 0))
                        .foregroundStyle(by: .value("阶段", "深睡"))
                    BarMark(x: .value("日期", label), y: .value("小时", item.sleepCoreHours ?? (item.sleepHours ?? 0)))
                        .foregroundStyle(by: .value("阶段", "核心"))
                    BarMark(x: .value("日期", label), y: .value("小时", item.sleepRemHours ?? 0))
                        .foregroundStyle(by: .value("阶段", "REM"))
                }
                RuleMark(y: .value("建议", 7.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundStyle(.gray.opacity(0.6))
            }
            .chartForegroundStyleScale([
                "深睡": Color.indigo,
                "核心": Color.blue,
                "REM": Color.cyan
            ])
            .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
            .frame(height: 175)
        }
        .padding(16)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func stageLegend(_ title: String, _ hours: Double, _ total: Double, _ color: Color) -> some View {
        let pct = total > 0 ? Int(round((hours / total) * 100)) : 0
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 6, height: 6)
                Text(title).font(.caption2).foregroundColor(.secondary)
            }
            Text("\(String(format: "%.1f", hours))h (\(pct)%)")
                .font(.caption2.bold())
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
