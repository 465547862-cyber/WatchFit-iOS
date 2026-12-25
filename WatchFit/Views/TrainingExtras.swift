import SwiftUI
import Charts

// MARK: - Barbell Plate Calculator (Strong / Xunji style)
struct PlateCalculatorSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var targetWeightKg: Double = 80
    @State private var barWeightKg: Double = 20

    private let availablePlates: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25]

    private var perSidePlates: [(weight: Double, count: Int)] {
        var remaining = max(0, (targetWeightKg - barWeightKg) / 2.0)
        var result: [(Double, Int)] = []
        for plate in availablePlates {
            let count = Int(floor((remaining + 0.001) / plate))
            if count > 0 {
                result.append((plate, count))
                remaining -= Double(count) * plate
            }
        }
        return result
    }

    private var actualWeight: Double {
        let sideSum = perSidePlates.reduce(0.0) { $0 + $1.weight * Double($1.count) }
        return barWeightKg + sideSum * 2
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Text("目标总重量 (kg)").font(.caption).foregroundColor(.secondary)
                    HStack(spacing: 16) {
                        Button("-2.5") { targetWeightKg = max(barWeightKg, targetWeightKg - 2.5) }
                            .buttonStyle(.bordered)
                        TextField("kg", value: $targetWeightKg, format: .number)
                            .keyboardType(.decimalPad)
                            .font(.largeTitle.bold().monospacedDigit())
                            .multilineTextAlignment(.center)
                            .frame(width: 110)
                        Button("+2.5") { targetWeightKg += 2.5 }
                            .buttonStyle(.bordered)
                    }

                    Picker("杠铃杆重", selection: $barWeightKg) {
                        Text("标准杆 20kg").tag(20.0)
                        Text("轻杆 15kg").tag(15.0)
                        Text("史密斯 10kg").tag(10.0)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(16)
                .background(Color(white: 0.11))
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // Visual Barbell Preview
                VStack(spacing: 10) {
                    Text("单边配片方案（实际总重 \(String(format: "%g", actualWeight)) kg）")
                        .font(.subheadline.bold())
                        .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))

                    if perSidePlates.isEmpty {
                        Text("仅空杆（无需加片）")
                            .foregroundColor(.secondary)
                            .padding(.vertical, 24)
                    } else {
                        HStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.gray.opacity(0.6))
                                .frame(width: 34, height: 10)
                            ForEach(Array(perSidePlates.enumerated()), id: \.offset) { _, item in
                                ForEach(0..<item.count, id: \.self) { _ in
                                    VStack(spacing: 2) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(plateColor(item.weight))
                                            .frame(width: 24, height: plateHeight(item.weight))
                                            .overlay(
                                                Text(String(format: "%g", item.weight))
                                                    .font(.system(size: 9, weight: .bold))
                                                    .foregroundColor(.black)
                                            )
                                    }
                                }
                            }
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.gray.opacity(0.6))
                                .frame(width: 18, height: 10)
                        }
                        .frame(height: 92)

                        VStack(spacing: 6) {
                            ForEach(Array(perSidePlates.enumerated()), id: \.offset) { _, item in
                                HStack {
                                    Circle().fill(plateColor(item.weight)).frame(width: 10, height: 10)
                                    Text("\(String(format: "%g", item.weight)) kg 杠铃片")
                                    Spacer()
                                    Text("单边 × \(item.count) 片（共 \(item.count * 2) 片）")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.cyan)
                                }
                            }
                        }
                        .padding(.top, 6)
                    }
                }
                .padding(16)
                .background(Color(white: 0.11))
                .clipShape(RoundedRectangle(cornerRadius: 18))

                Spacer()
            }
            .padding(16)
            .background(Color.black)
            .navigationTitle("杠铃配重计算器")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func plateColor(_ w: Double) -> Color {
        switch w {
        case 25: return .red
        case 20: return .blue
        case 15: return .yellow
        case 10: return .green
        case 5: return .white
        case 2.5: return .orange
        default: return .gray
        }
    }

    private func plateHeight(_ w: Double) -> CGFloat {
        switch w {
        case 25, 20: return 76
        case 15: return 66
        case 10: return 56
        case 5: return 46
        default: return 36
        }
    }
}

// MARK: - Single Exercise PR & 1RM Progress Sheet
struct ExerciseProgressSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State var selectedExerciseName: String

    private var points: [ExerciseHistoryPoint] {
        store.history(for: selectedExerciseName)
    }

    private var best1RM: Double { points.map { $0.estimated1RM }.max() ?? 0 }
    private var bestWeight: Double { points.map { $0.bestWeightKg }.max() ?? 0 }
    private var bestVolume: Double { points.map { $0.totalVolume }.max() ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("选择动作", selection: $selectedExerciseName) {
                        ForEach(store.allExercises) { ex in
                            Text(ex.name).tag(ex.name)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color(white: 0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // PR Summary Tiles
                    HStack(spacing: 10) {
                        prBox("历史最高 1RM", "\(Int(round(best1RM))) kg", .orange)
                        prBox("最大重量 PR", "\(String(format: "%g", bestWeight)) kg", Color(red: 0.57, green: 0.91, blue: 0.16))
                        prBox("单次最高容量", "\(Int(round(bestVolume))) kg", .cyan)
                    }

                    // 1RM Progress Chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("预估 1RM 进步曲线 (kg)").font(.headline)
                        if points.isEmpty {
                            Text("该动作暂无正式组历史记录，完成训练后会自动生成 PR 曲线。")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.vertical, 30)
                        } else {
                            Chart(points) { pt in
                                LineMark(
                                    x: .value("日期", DateKey.shortLabel(from: pt.dateKey)),
                                    y: .value("1RM", pt.estimated1RM)
                                )
                                .foregroundStyle(.orange)
                                .interpolationMethod(.catmullRom)
                                PointMark(
                                    x: .value("日期", DateKey.shortLabel(from: pt.dateKey)),
                                    y: .value("1RM", pt.estimated1RM)
                                )
                                .foregroundStyle(.orange)
                            }
                            .chartYScale(domain: .automatic(includesZero: false))
                            .frame(height: 180)
                        }
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // History Table
                    if !points.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("历史记录明细").font(.headline)
                            ForEach(points.reversed()) { pt in
                                HStack {
                                    Text(pt.dateKey).font(.caption).foregroundColor(.secondary)
                                    Spacer()
                                    Text("最大 \(String(format: "%g", pt.bestWeightKg))kg · 1RM \(Int(round(pt.estimated1RM)))kg · 容量 \(Int(round(pt.totalVolume)))kg")
                                        .font(.caption.monospacedDigit())
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding(16)
                        .background(Color(white: 0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("动作 PR 与 1RM")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
        }
    }

    private func prBox(_ title: String, _ val: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            Text(val).font(.headline.bold()).foregroundColor(color).monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(white: 0.11))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - 35-Day Workout Heatmap (GitHub green squares style)
struct WorkoutHeatmapCard: View {
    let completedDates: Set<String>

    private var last35Days: [String] {
        let cal = Calendar.current
        let today = Date()
        return (0..<35).reversed().compactMap { offset in
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DateKey.string(from: d)
        }
    }

    var body: some View {
        let trainedCount = last35Days.filter { completedDates.contains($0) }.count
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("近 35 天训练打卡").font(.headline)
                Spacer()
                Text("累计 \(trainedCount) 练")
                    .font(.caption.bold())
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 5) {
                ForEach(last35Days, id: \.self) { key in
                    let done = completedDates.contains(key)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(done ? Color(red: 0.57, green: 0.91, blue: 0.16) : Color(white: 0.16))
                        .frame(height: 18)
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
