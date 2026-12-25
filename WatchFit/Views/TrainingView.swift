import SwiftUI

struct TrainingView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var healthManager: HealthKitManager

    @State private var showLiveSession = false
    @State private var showNewTemplate = false
    @State private var showPlateCalc = false
    @State private var showProgressSheet = false
    @State private var showTutorialLibrary = false
    @State private var showFormCheck = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Resume active workout banner
                    if let activeName = store.activeSessionPlanName {
                        Button {
                            showLiveSession = true
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("训练进行中 · 点击继续")
                                        .font(.caption.bold())
                                        .foregroundColor(.black.opacity(0.75))
                                    Text(activeName)
                                        .font(.headline.bold())
                                        .foregroundColor(.black)
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.black)
                            }
                            .padding(16)
                            .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                    } else if let nextPlan = store.recommendedNextTemplate {
                        // Smart 3-Day Split Next-Up Recommendation Card
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("三分化轮换 · 今日推荐", systemImage: "sparkles")
                                    .font(.caption.bold())
                                    .foregroundColor(.cyan)
                                Spacer()
                                if let last = store.completedSessions.first {
                                    Text("上次：\(last.dateKey)")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(nextPlan.name).font(.headline)
                                    Text(nextPlan.subtitle).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button("一键开练") {
                                    store.startSession(from: nextPlan)
                                    showLiveSession = true
                                }
                                .font(.subheadline.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .foregroundColor(.black)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(16)
                        .background(
                            LinearGradient(colors: [Color.cyan.opacity(0.14), Color(white: 0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    // AI Camera Form Check Banner
                    Button {
                        showFormCheck = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "figure.strengthtraining.traditional")
                                .font(.title2)
                                .foregroundColor(.black)
                                .padding(8)
                                .background(Color.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("AI 相机动作纠错（实时骨架 + 教练点评）")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                Text("打开相机实时测深蹲/硬拉/卧推角度，抓拍 AI 评分纠错")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
                        }
                        .padding(14)
                        .background(Color(white: 0.11))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Quick Utility Row: Exercise Tutorials + 1RM Analytics + Plate Calculator
                    HStack(spacing: 8) {
                        Button {
                            showTutorialLibrary = true
                        } label: {
                            Label("动作教程", systemImage: "book.fill")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(Color(white: 0.13))
                                .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            showProgressSheet = true
                        } label: {
                            Label("1RM / PR", systemImage: "chart.line.uptrend.xyaxis")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(Color(white: 0.13))
                                .foregroundColor(.orange)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            showPlateCalc = true
                        } label: {
                            Label("配重计算", systemImage: "scalemass.fill")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(Color(white: 0.13))
                                .foregroundColor(.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    // Weekly Muscle Group Working Sets Tracker
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("本周肌群有效组数（近 7 天）").font(.headline)
                            Spacer()
                            Text("正式组").font(.caption2).foregroundColor(.secondary)
                        }
                        let stats = store.weeklyMuscleSets()
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(stats, id: \.group) { item in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(item.group.rawValue).font(.caption.bold())
                                        Spacer()
                                        Text("\(item.sets)/\(item.target) 组")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundColor(item.sets >= item.target ? Color(red: 0.57, green: 0.91, blue: 0.16) : .secondary)
                                    }
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(Color(white: 0.18))
                                            Capsule()
                                                .fill(item.sets >= item.target ? Color(red: 0.57, green: 0.91, blue: 0.16) : .cyan)
                                                .frame(width: geo.size.width * min(1, CGFloat(item.sets) / CGFloat(max(1, item.target))))
                                        }
                                    }
                                    .frame(height: 6)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // 35-Day Check-in Heatmap
                    WorkoutHeatmapCard(completedDates: Set(store.completedSessions.map { $0.dateKey }))

                    // Training Plans
                    HStack {
                        Text("三分化与自定义模板").font(.headline)
                        Spacer()
                        Button {
                            showNewTemplate = true
                        } label: {
                            Label("新建计划", systemImage: "plus").font(.caption.bold())
                        }
                        .tint(.cyan)
                    }

                    ForEach(store.templates) { tpl in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(tpl.name).font(.headline)
                                    Text(tpl.subtitle).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button("开始练") {
                                    store.startSession(from: tpl)
                                    showLiveSession = true
                                }
                                .font(.subheadline.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .foregroundColor(.black)
                                .clipShape(Capsule())
                            }
                            if let warmup = tpl.warmupTips, !warmup.isEmpty {
                                Text(warmup)
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                            }
                            let names = tpl.exercises.map { "\($0.exerciseName) \($0.targetSets)×\($0.targetReps)" }.joined(separator: " · ")
                            Text(names).font(.caption).foregroundColor(.secondary).lineLimit(2)
                        }
                        .padding(16)
                        .background(Color(white: 0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    Button {
                        store.startEmptySession()
                        showLiveSession = true
                    } label: {
                        Label("开始自由训练（空白记录）", systemImage: "plus.circle")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color(white: 0.14))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Completed Workout History
                    Text("训练历史记录").font(.headline).padding(.top, 4)

                    if store.completedSessions.isEmpty {
                        Text("完成一次力量训练后，这里会自动统计总容量、动作明细和 1RM 进步。")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(white: 0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        ForEach(store.completedSessions.prefix(15)) { session in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(session.planName).font(.subheadline.bold())
                                        Text("\(session.dateKey) · \(session.durationMinutes) 分钟 · \(session.completedSetsCount) 正式组")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing) {
                                        Text("\(Int(round(session.totalVolume))) kg")
                                            .font(.headline.bold())
                                            .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                                        Text("正式容量").font(.caption2).foregroundColor(.secondary)
                                    }
                                }

                                ForEach(session.exercises) { ex in
                                    if ex.workingSetsCount > 0 {
                                        HStack {
                                            Text(ex.exerciseName).font(.caption).foregroundColor(.white.opacity(0.85))
                                            Spacer()
                                            Text("\(ex.workingSetsCount)组 · 1RM \(Int(round(ex.bestEstimated1RM)))kg")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                            }
                            .padding(14)
                            .background(Color(white: 0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("训记训练")
            .fullScreenCover(isPresented: $showLiveSession) { LiveWorkoutSessionView() }
            .sheet(isPresented: $showNewTemplate) { NewTemplateSheet() }
            .sheet(isPresented: $showPlateCalc) { PlateCalculatorSheet() }
            .sheet(isPresented: $showProgressSheet) {
                ExerciseProgressSheet(selectedExerciseName: store.allExercises.first?.name ?? "杠铃平板卧推")
            }
            .sheet(isPresented: $showTutorialLibrary) {
                ExerciseLibrarySheet()
            }
            .sheet(isPresented: $showFormCheck) {
                FormCheckSheet()
            }
        }
    }
}

// MARK: - Live Workout Session View (Set Kinds + RPE + Plate Calc + Rest Timer)
struct LiveWorkoutSessionView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var healthManager: HealthKitManager
    @Environment(\.dismiss) var dismiss

    @State private var showExercisePicker = false
    @State private var showPlateCalc = false
    @State private var showFinishAlert = false

    private var totalVolume: Double {
        store.activeExercises.reduce(0) { $0 + $1.totalVolume }
    }

    private var completedWorkingSets: Int {
        store.activeExercises.reduce(0) { $0 + $1.workingSetsCount }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    statBlock(title: "正式容量", value: "\(Int(round(totalVolume))) kg", color: Color(red: 0.57, green: 0.91, blue: 0.16))
                    Divider().frame(height: 28)
                    statBlock(title: "已完成正式组", value: "\(completedWorkingSets) 组", color: .cyan)
                    Divider().frame(height: 28)
                    statBlock(title: "动作数", value: "\(store.activeExercises.count)", color: .orange)
                }
                .padding(.vertical, 10)
                .background(Color(white: 0.09))

                if store.isRestTimerRunning {
                    HStack {
                        Image(systemName: "timer").foregroundColor(.cyan)
                        Text("组间休息 \(formatRest(store.restSecondsRemaining))")
                            .font(.headline.monospacedDigit())
                            .foregroundColor(.cyan)
                        Spacer()
                        Button("-15s") { store.adjustRestTimer(by: -15) }
                            .font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Color(white: 0.2)).clipShape(Capsule())
                        Button("+15s") { store.adjustRestTimer(by: 15) }
                            .font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Color(white: 0.2)).clipShape(Capsule())
                        Button("跳过") { store.stopRestTimer() }
                            .font(.caption.bold()).foregroundColor(.orange)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.cyan.opacity(0.14))
                }

                ScrollView {
                    VStack(spacing: 14) {
                        ForEach($store.activeExercises) { $ex in
                            ExerciseSessionCard(exercise: $ex)
                        }

                        Button {
                            showExercisePicker = true
                        } label: {
                            Label("添加动作", systemImage: "plus.circle.fill")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Color(white: 0.15))
                                .foregroundColor(.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(14)
                }
            }
            .background(Color.black)
            .navigationTitle(store.activeSessionPlanName ?? "训练中")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("收起") { dismiss() }.foregroundColor(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button { showPlateCalc = true } label: {
                            Image(systemName: "scalemass.fill").foregroundColor(.cyan)
                        }
                        Button("完成") { showFinishAlert = true }
                            .font(.headline)
                            .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                    }
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                ExercisePickerSheet { def in store.addExerciseToActiveSession(def) }
            }
            .sheet(isPresented: $showPlateCalc) { PlateCalculatorSheet() }
            .alert("结束并保存本次训练？", isPresented: $showFinishAlert) {
                Button("保存并同步 Apple 健康") {
                    store.finishActiveSession(healthManager: healthManager)
                    dismiss()
                }
                Button("放弃本次训练", role: .destructive) {
                    store.cancelActiveSession()
                    dismiss()
                }
                Button("继续练", role: .cancel) {}
            } message: {
                Text("已完成 \(completedWorkingSets) 组正式组，总容量 \(Int(round(totalVolume))) kg。")
            }
        }
    }

    private func statBlock(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline.bold()).foregroundColor(color).monospacedDigit()
            Text(title).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func formatRest(_ sec: Int) -> String {
        String(format: "%02d:%02d", sec / 60, sec % 60)
    }
}

struct ExerciseSessionCard: View {
    @EnvironmentObject var store: AppStore
    @Binding var exercise: WorkoutExerciseLog
    @State private var showNoteAlert = false
    @State private var noteDraft = ""
    @State private var showTutorial = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(exercise.exerciseName).font(.headline)
                        if let ss = exercise.supersetTag {
                            Text("超级组 \(ss)")
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.purple.opacity(0.28))
                                .foregroundColor(.purple)
                                .clipShape(Capsule())
                        }
                    }
                    if let note = store.exerciseNotes[exercise.exerciseName], !note.isEmpty {
                        Text("📝 \(note)")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                    if let tip = store.overloadSuggestion(for: exercise.exerciseName) {
                        Text(tip).font(.caption2).foregroundColor(.cyan)
                    } else {
                        Text("\(exercise.muscleGroup.rawValue) · 点击组号切 热身(W)/递减(D)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                Button {
                    showTutorial = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundColor(.cyan)
                }
                Menu {
                    Button("器械/动作备注") {
                        noteDraft = store.exerciseNotes[exercise.exerciseName] ?? ""
                        showNoteAlert = true
                    }
                    Button(exercise.supersetTag == nil ? "标记为 超级组 A" : (exercise.supersetTag == "A" ? "切换为 超级组 B" : "取消超级组")) {
                        if exercise.supersetTag == nil { exercise.supersetTag = "A" }
                        else if exercise.supersetTag == "A" { exercise.supersetTag = "B" }
                        else { exercise.supersetTag = nil }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }

            HStack(spacing: 6) {
                Text("组").frame(width: 32, alignment: .center)
                Text("重量(kg)").frame(maxWidth: .infinity)
                Text("次数").frame(width: 58)
                Text("RPE").frame(width: 48)
                Text("完成").frame(width: 38)
            }
            .font(.caption2)
            .foregroundColor(.secondary)

            ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { idx, _ in
                let kind = exercise.sets[idx].kind
                let workingIndex = exercise.sets[0...idx].filter { $0.kind != .warmup }.count
                HStack(spacing: 6) {
                    Button {
                        exercise.sets[idx].kind = kind.next
                    } label: {
                        Text(kind == .working ? "\(workingIndex)" : kind.badgeText)
                            .font(.caption.bold())
                            .frame(width: 32, height: 32)
                            .background(kind == .warmup ? Color.orange.opacity(0.22) : (kind == .drop ? Color.purple.opacity(0.25) : Color(white: 0.18)))
                            .foregroundColor(kind == .warmup ? .orange : (kind == .drop ? .purple : .white))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    TextField("kg", value: $exercise.sets[idx].weightKg, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 7)
                        .background(Color(white: 0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    TextField("次", value: $exercise.sets[idx].reps, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 58)
                        .padding(.vertical, 7)
                        .background(Color(white: 0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    TextField("-", value: $exercise.sets[idx].rpe, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 48)
                        .padding(.vertical, 7)
                        .background(Color(white: 0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Button {
                        exercise.sets[idx].isCompleted.toggle()
                        if exercise.sets[idx].isCompleted && exercise.sets[idx].kind != .warmup {
                            store.startRestTimer(seconds: exercise.restSeconds, exerciseName: exercise.exerciseName)
                        }
                    } label: {
                        Image(systemName: exercise.sets[idx].isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.title2)
                            .foregroundColor(exercise.sets[idx].isCompleted ? Color(red: 0.57, green: 0.91, blue: 0.16) : .gray)
                    }
                    .frame(width: 38)
                }
            }

            HStack {
                Button {
                    let last = exercise.sets.last ?? WorkoutSetEntry(weightKg: 20, reps: 10)
                    exercise.sets.append(WorkoutSetEntry(weightKg: last.weightKg, reps: last.reps, isCompleted: false, kind: .working))
                } label: {
                    Label("加正式组", systemImage: "plus").font(.caption.bold()).foregroundColor(.cyan)
                }
                Spacer()
                if exercise.sets.count > 1 {
                    Button("删末组") { _ = exercise.sets.popLast() }
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .padding(.top, 2)
        }
        .padding(14)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .alert("器械/动作永久备注", isPresented: $showNoteAlert) {
            TextField("如：史密斯凳第4档 / 宽握把", text: $noteDraft)
            Button("保存") { store.setExerciseNote(noteDraft, for: exercise.exerciseName) }
            Button("取消", role: .cancel) {}
        } message: {
            Text("备注会永久关联「\(exercise.exerciseName)」，每次开练自动显示。")
        }
        .sheet(isPresented: $showTutorial) {
            ExerciseTutorialSheet(exerciseName: exercise.exerciseName, muscleGroup: exercise.muscleGroup)
        }
    }
}

struct ExercisePickerSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    var onSelect: (ExerciseDefinition) -> Void

    @State private var selectedGroup: MuscleGroup? = nil
    @State private var customName = ""

    private var filtered: [ExerciseDefinition] {
        store.allExercises.filter { selectedGroup == nil || $0.muscleGroup == selectedGroup }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("按肌群筛选") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            chipButton(title: "全部", active: selectedGroup == nil) { selectedGroup = nil }
                            ForEach(MuscleGroup.allCases) { g in
                                chipButton(title: g.rawValue, active: selectedGroup == g) { selectedGroup = g }
                            }
                        }
                    }
                }
                Section("动作库") {
                    ForEach(filtered) { ex in
                        Button {
                            onSelect(ex)
                            dismiss()
                        } label: {
                            HStack {
                                Text(ex.name).foregroundColor(.white)
                                Spacer()
                                Text(ex.muscleGroup.rawValue).font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
                Section("新增自定义动作") {
                    HStack {
                        TextField("输入动作名称（如：哈克深蹲）", text: $customName)
                        Button("添加") {
                            let trimmed = customName.trimmingCharacters(in: .whitespaces)
                            guard !trimmed.isEmpty else { return }
                            let def = ExerciseDefinition(name: trimmed, muscleGroup: selectedGroup ?? .chest)
                            store.customExercises.append(def)
                            store.save()
                            onSelect(def)
                            dismiss()
                        }
                        .disabled(customName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
            .navigationTitle("选择动作")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
        }
    }

    private func chipButton(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(active ? Color(red: 0.57, green: 0.91, blue: 0.16) : Color(white: 0.18))
            .foregroundColor(active ? .black : .white)
            .clipShape(Capsule())
    }
}

struct NewTemplateSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var subtitle = "自定义三分化计划"
    @State private var selectedExercises: [ExerciseDefinition] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("计划名称") {
                    TextField("例如：三分化 · 胸肩三头", text: $name)
                    TextField("备注", text: $subtitle)
                }
                Section("勾选包含动作（已选 \(selectedExercises.count) 个）") {
                    ForEach(store.allExercises) { ex in
                        let isChosen = selectedExercises.contains(ex)
                        Button {
                            if isChosen { selectedExercises.removeAll { $0 == ex } }
                            else { selectedExercises.append(ex) }
                        } label: {
                            HStack {
                                Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(isChosen ? Color(red: 0.57, green: 0.91, blue: 0.16) : .gray)
                                Text(ex.name).foregroundColor(.white)
                                Spacer()
                                Text(ex.muscleGroup.rawValue).font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("新建训练模板")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        let items = selectedExercises.map {
                            TemplateExerciseItem(exerciseName: $0.name, muscleGroup: $0.muscleGroup, targetSets: 4, targetReps: 10, defaultWeightKg: 20, restSeconds: $0.defaultRestSeconds)
                        }
                        store.templates.insert(WorkoutTemplate(name: name.isEmpty ? "自定义计划" : name, subtitle: subtitle, splitTag: "自定义", exercises: items), at: 0)
                        store.save()
                        dismiss()
                    }
                    .disabled(selectedExercises.isEmpty)
                }
            }
        }
    }
}
