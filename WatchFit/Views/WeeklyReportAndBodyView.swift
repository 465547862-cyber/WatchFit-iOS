import SwiftUI

// MARK: - Weekly Workout Report Card Sheet
struct WeeklyReportSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        let r = store.buildWeeklyReport()
        let tons = r.totalVolumeKg / 1000.0
        let cars = max(0, Int(round(tons / 1.5)))

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Poster-style Hero Card
                    VStack(spacing: 14) {
                        HStack {
                            Label("WatchFit 周报战绩", systemImage: "flame.fill")
                                .font(.caption.bold())
                                .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                            Spacer()
                            Text("近 7 天").font(.caption2).foregroundColor(.secondary)
                        }

                        VStack(spacing: 4) {
                            Text(String(format: "%.1f 吨", tons))
                                .font(.system(size: 44, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                            Text(tons > 0 ? "本周累计举起 \(Int(round(r.totalVolumeKg))) kg（约等于 \(cars) 辆小轿车）" : "本周尚未记录力量训练")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 6)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            statTile("出勤次数", "\(r.workoutsCount) 练", .cyan)
                            statTile("正式组数", "\(r.totalWorkingSets) 组", .orange)
                            statTile("日均睡眠", r.avgSleepHours > 0 ? String(format: "%.1f h", r.avgSleepHours) : "--", .indigo)
                            statTile("日均动态消耗", r.avgActiveKcal > 0 ? "\(Int(round(r.avgActiveKcal))) kcal" : "--", Color(red: 0.98, green: 0.07, blue: 0.31))
                        }

                        if r.topExercise1RM > 0 {
                            HStack {
                                Image(systemName: "trophy.fill").foregroundColor(.yellow)
                                Text("本周最强动作：\(r.topExerciseName)（1RM ≈ \(Int(round(r.topExercise1RM))) kg）")
                                    .font(.caption.bold())
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.yellow.opacity(0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(18)
                    .background(
                        LinearGradient(colors: [Color(white: 0.14), Color(white: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("本周训练战报")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
        }
    }

    private func statTile(_ title: String, _ val: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            Text(val).font(.headline.bold()).foregroundColor(color).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(white: 0.14))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Body Measurements Sheet (Waist / Chest / Arm / Thigh)
struct BodyMeasurementsSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    @State private var waist = ""
    @State private var chest = ""
    @State private var arm = ""
    @State private var thigh = ""

    var body: some View {
        NavigationStack {
            List {
                Section("记录今日体围 (cm)") {
                    HStack { Text("腰围"); Spacer(); TextField("如 78.5", text: $waist).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                    HStack { Text("胸围"); Spacer(); TextField("如 100.0", text: $chest).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                    HStack { Text("臂围"); Spacer(); TextField("如 37.5", text: $arm).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                    HStack { Text("大腿围"); Spacer(); TextField("如 57.0", text: $thigh).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }

                    Button("保存本次围度记录") {
                        let w = Double(waist), c = Double(chest), a = Double(arm), t = Double(thigh)
                        guard w != nil || c != nil || a != nil || t != nil else { return }
                        store.addBodyMeasurement(waist: w, chest: c, arm: a, thigh: t)
                        waist = ""; chest = ""; arm = ""; thigh = ""
                    }
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                }

                Section("历史围度变化") {
                    if store.bodyMeasurements.isEmpty {
                        Text("建议每周同一天晨起空腹测量一次，比单看体重更准确反映增肌减脂效果。")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(store.bodyMeasurements) { m in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(m.dateKey).font(.caption.bold()).foregroundColor(.cyan)
                                HStack(spacing: 12) {
                                    if let w = m.waistCm { Text("腰 \(String(format: "%.1f", w))") }
                                    if let c = m.chestCm { Text("胸 \(String(format: "%.1f", c))") }
                                    if let a = m.armCm { Text("臂 \(String(format: "%.1f", a))") }
                                    if let t = m.thighCm { Text("腿 \(String(format: "%.1f", t))") }
                                }
                                .font(.caption)
                                .foregroundColor(.white)
                            }
                        }
                    }
                }
            }
            .navigationTitle("体围记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } }
            }
        }
    }
}
