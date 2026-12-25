import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var healthManager: HealthKitManager
    var switchToTab: (Int) -> Void

    @State private var selectedDate: Date = Date()
    @State private var showWeightAlert = false
    @State private var weightInput = ""
    @State private var showBodySheet = false
    @State private var showWeeklyReport = false

    private var dateKey: String { DateKey.string(from: selectedDate) }
    private var metrics: DailyHealthMetric { store.dailyMetrics[dateKey] ?? DailyHealthMetric(dateKey: dateKey) }
    private var nutrition: (kcal: Double, p: Double, c: Double, f: Double) { store.nutritionTotals(for: dateKey) }

    private var activeKcal: Double { metrics.activeKcal ?? 0 }
    private var tdee: Double { store.profile.bmr + activeKcal }
    private var targetIntake: Double { max(1200, tdee + store.profile.goal.calorieAdjustment) }
    private var diff: Double { tdee - nutrition.kcal }
    private var waterMl: Int { metrics.waterMl ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let toast = store.toastMessage {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                            Text(toast).font(.caption.bold())
                            Spacer()
                            Button("✕") { store.toastMessage = nil }.font(.caption)
                        }
                        .padding(12)
                        .background(Color.green.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Calorie Balance Hero Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("今日热量收支").font(.headline)
                            Spacer()
                            Text(statusBadgeText)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(statusBadgeColor.opacity(0.18))
                                .foregroundColor(statusBadgeColor)
                                .clipShape(Capsule())
                        }

                        HStack(spacing: 18) {
                            EnergyRingView(intake: nutrition.kcal, tdee: tdee, targetIntake: targetIntake)
                                .frame(width: 112, height: 112)

                            VStack(alignment: .leading, spacing: 8) {
                                metricRow(color: Color(red: 0.98, green: 0.07, blue: 0.31), label: "总消耗", value: "\(Int(round(tdee))) kcal")
                                Text("基础 \(Int(store.profile.bmr)) + 手表 \(Int(activeKcal))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .padding(.leading, 14)
                                    .padding(.top, -4)
                                metricRow(color: .orange, label: "已摄入", value: "\(Int(round(nutrition.kcal))) kcal")
                                metricRow(
                                    color: diff >= 0 ? Color(red: 0.57, green: 0.91, blue: 0.16) : .orange,
                                    label: diff >= 0 ? "热量缺口" : "热量盈余",
                                    value: "\(Int(abs(round(diff)))) kcal",
                                    bold: true
                                )
                            }
                        }

                        Divider().opacity(0.25)

                        HStack(spacing: 12) {
                            macroBar(title: "蛋白质", current: nutrition.p, target: store.profile.proteinTarget, color: .orange)
                            macroBar(title: "碳水", current: nutrition.c, target: store.profile.carbsTarget, color: .cyan)
                            macroBar(title: "脂肪", current: nutrition.f, target: store.profile.fatTarget, color: .purple)
                        }
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Water & Morning Body Weight Row
                    HStack(spacing: 12) {
                        // Water Tracker
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Label("饮水", systemImage: "drop.fill").font(.caption.bold()).foregroundColor(.cyan)
                                Spacer()
                                Text("\(waterMl)/\(store.profile.waterTargetMl)").font(.caption2).foregroundColor(.secondary)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color(white: 0.18))
                                    Capsule().fill(Color.cyan)
                                        .frame(width: geo.size.width * min(1, CGFloat(waterMl) / CGFloat(max(500, store.profile.waterTargetMl))))
                                }
                            }
                            .frame(height: 6)

                            HStack(spacing: 6) {
                                Button("+250ml") { store.addWater(250, for: dateKey) }
                                    .font(.caption2.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(Color.cyan.opacity(0.18))
                                    .foregroundColor(.cyan)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Button("+500ml") { store.addWater(500, for: dateKey) }
                                    .font(.caption2.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(Color.cyan.opacity(0.18))
                                    .foregroundColor(.cyan)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(12)
                        .background(Color(white: 0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // Body Weight Tracker
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Label("晨起体重", systemImage: "scalemass").font(.caption.bold()).foregroundColor(.orange)
                                Spacer()
                                Button("记录") {
                                    weightInput = String(format: "%.1f", metrics.bodyWeightKg ?? store.profile.weightKg)
                                    showWeightAlert = true
                                }
                                .font(.caption2.bold())
                                .foregroundColor(.cyan)
                            }
                            HStack(alignment: .firstTextBaseline, spacing: 2) {
                                Text(metrics.bodyWeightKg.map { String(format: "%.1f", $0) } ?? "--")
                                    .font(.title3.bold())
                                    .monospacedDigit()
                                Text("kg").font(.caption2).foregroundColor(.secondary)
                            }
                            if let avg7 = store.sevenDayWeightAverage(upTo: dateKey) {
                                Text("7日均重 \(String(format: "%.1f", avg7)) kg")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("点击右上记录")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color(white: 0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Daily Supplements Check-in Bar (Creatine / Protein / Fish Oil / D3)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("每日补剂打卡", systemImage: "pills.fill").font(.caption.bold()).foregroundColor(.purple)
                            Spacer()
                            Button("体围记录") { showBodySheet = true }
                                .font(.caption2.bold()).foregroundColor(.cyan)
                            Text("·").foregroundColor(.secondary)
                            Button("周报战绩") { showWeeklyReport = true }
                                .font(.caption2.bold()).foregroundColor(.orange)
                        }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(store.supplementList, id: \.self) { sup in
                                    let taken = store.isSupplementTaken(sup, for: dateKey)
                                    Button {
                                        store.toggleSupplement(sup, for: dateKey)
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: taken ? "checkmark.circle.fill" : "circle")
                                                .font(.caption)
                                            Text(sup).font(.caption.bold())
                                        }
                                        .padding(.horizontal, 11)
                                        .padding(.vertical, 7)
                                        .background(taken ? Color(red: 0.57, green: 0.91, blue: 0.16).opacity(0.22) : Color(white: 0.15))
                                        .foregroundColor(taken ? Color(red: 0.57, green: 0.91, blue: 0.16) : .secondary)
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if let deloadTip = store.deloadRecommendation {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                            Text(deloadTip).font(.caption).foregroundColor(.white.opacity(0.9))
                        }
                        .padding(14)
                        .background(Color.orange.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Apple Watch HealthKit Vitals
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Apple Watch 体征").font(.headline)
                            Spacer()
                            Button {
                                Task { await healthManager.syncLastDays(30, into: store) }
                            } label: {
                                Label(healthManager.isSyncing ? "同步中" : "同步健康", systemImage: "arrow.triangle.2.circlepath")
                                    .font(.caption.bold())
                            }
                            .tint(.cyan)
                        }

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            vitalTile(title: "动态消耗", value: "\(Int(activeKcal))", unit: "kcal", color: Color(red: 0.98, green: 0.07, blue: 0.31))
                            vitalTile(title: "静息心率", value: metrics.restingHR.map { "\(Int($0))" } ?? "--", unit: "bpm", color: .pink)
                            vitalTile(title: "HRV", value: metrics.hrvMs.map { "\(Int($0))" } ?? "--", unit: "ms", color: .purple)
                            vitalTile(title: "睡眠", value: metrics.sleepHours.map { String(format: "%.1f", $0) } ?? "--", unit: "h", color: .cyan)
                        }
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Readiness Card
                    let readiness = store.readiness(for: dateKey)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("今日恢复与训练建议").font(.headline)
                            Spacer()
                            Text(readiness.score.map { "\($0) 分" } ?? "-- 分")
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                        }
                        Text(readiness.message)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Quick Action Buttons
                    HStack(spacing: 12) {
                        Button {
                            switchToTab(1)
                        } label: {
                            Label("三分化训练", systemImage: "dumbbell.fill")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        Button {
                            switchToTab(2)
                        } label: {
                            Label("记一餐", systemImage: "plus.circle.fill")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Color(white: 0.16))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("今日概览")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 6) {
                        Button {
                            selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
                        } label: { Image(systemName: "chevron.left") }

                        Button(Calendar.current.isDateInToday(selectedDate) ? "今天" : DateKey.shortLabel(from: dateKey)) {
                            selectedDate = Date()
                        }
                        .font(.caption.bold())

                        Button {
                            selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
                        } label: { Image(systemName: "chevron.right") }
                    }
                }
            }
            .alert("记录体重 (kg)", isPresented: $showWeightAlert) {
                TextField("如 71.5", text: $weightInput).keyboardType(.decimalPad)
                Button("保存") {
                    if let kg = Double(weightInput), kg > 25, kg < 250 {
                        store.logBodyWeight(kg, for: dateKey)
                    }
                }
                Button("取消", role: .cancel) {}
            }
            .sheet(isPresented: $showBodySheet) { BodyMeasurementsSheet() }
            .sheet(isPresented: $showWeeklyReport) { WeeklyReportSheet() }
        }
    }

    private var statusBadgeText: String {
        if nutrition.kcal == 0 { return "建议 \(Int(targetIntake)) kcal" }
        if store.profile.goal == .cut {
            if diff >= 200 && diff <= 650 { return "减脂缺口理想" }
            if diff > 650 { return "缺口偏大" }
            return "略超目标"
        } else if store.profile.goal == .bulk {
            return diff <= -100 ? "增肌盈余达标" : "建议加餐"
        }
        return abs(diff) <= 200 ? "收支平衡" : "略有偏差"
    }

    private var statusBadgeColor: Color {
        if nutrition.kcal == 0 { return .gray }
        if statusBadgeText.contains("理想") || statusBadgeText.contains("达标") || statusBadgeText.contains("平衡") {
            return Color(red: 0.57, green: 0.91, blue: 0.16)
        }
        return .orange
    }

    private func metricRow(color: Color, label: String, value: String, bold: Bool = false) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption).foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(bold ? .headline : .subheadline.weight(.semibold))
                .foregroundColor(bold ? color : .white)
                .monospacedDigit()
        }
    }

    private func macroBar(title: String, current: Double, target: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.caption2).foregroundColor(.secondary)
                Spacer()
                Text("\(Int(round(current)))/\(Int(target))g")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(white: 0.18))
                    Capsule().fill(color)
                        .frame(width: geo.size.width * min(1, CGFloat(current / max(1, target))))
                }
            }
            .frame(height: 6)
        }
    }

    private func vitalTile(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundColor(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value).font(.title2.bold()).foregroundColor(color).monospacedDigit()
                Text(unit).font(.caption).foregroundColor(color.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(white: 0.15))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct EnergyRingView: View {
    let intake: Double
    let tdee: Double
    let targetIntake: Double

    var body: some View {
        let outerProgress = min(1.0, max(0.04, tdee / max(tdee, 2600)))
        let innerProgress = min(1.0, max(0.04, intake / max(1, targetIntake)))
        let pct = Int(round((intake / max(1, targetIntake)) * 100))

        ZStack {
            Circle().stroke(Color(red: 0.98, green: 0.07, blue: 0.31).opacity(0.2), lineWidth: 10)
            Circle()
                .trim(from: 0, to: outerProgress)
                .stroke(Color(red: 0.98, green: 0.07, blue: 0.31), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Circle().stroke(Color(red: 0.57, green: 0.91, blue: 0.16).opacity(0.2), lineWidth: 10).padding(13)
            Circle()
                .trim(from: 0, to: innerProgress)
                .stroke(intake > targetIntake * 1.05 ? Color.orange : Color(red: 0.57, green: 0.91, blue: 0.16),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(13)

            VStack(spacing: 1) {
                Text("\(pct)%").font(.headline.bold()).monospacedDigit()
                Text("摄入").font(.caption2).foregroundColor(.secondary)
            }
        }
    }
}
