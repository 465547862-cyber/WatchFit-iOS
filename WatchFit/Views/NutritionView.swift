import SwiftUI

struct NutritionView: View {
    @EnvironmentObject var store: AppStore

    @State private var selectedDate = Date()
    @State private var selectedCategory: MealCategory = .lunch
    @State private var searchText = ""
    @State private var showCustomSheet = false
    @State private var showPhotoScanner = false
    @State private var copyFeedback: String? = nil

    private var dateKey: String { DateKey.string(from: selectedDate) }
    private var dayEntries: [MealEntry] { store.mealEntries.filter { $0.dateKey == dateKey } }
    private var totals: (kcal: Double, p: Double, c: Double, f: Double) { store.nutritionTotals(for: dateKey) }

    private var filteredPresets: [FoodPreset] {
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            return AppStore.foodPresets
        }
        return AppStore.foodPresets.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Summary Strip
                    HStack {
                        summaryCol("已摄入", "\(Int(round(totals.kcal)))", "kcal", .white)
                        summaryCol("蛋白质", "\(Int(round(totals.p)))", "g", .orange)
                        summaryCol("碳水", "\(Int(round(totals.c)))", "g", .cyan)
                        summaryCol("脂肪", "\(Int(round(totals.f)))", "g", .purple)
                    }
                    .padding(14)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if let msg = copyFeedback {
                        Text(msg)
                            .font(.caption.bold())
                            .foregroundColor(.green)
                    }

                    // AI Photo Calorie Recognition Hero Button
                    Button {
                        showPhotoScanner = true
                    } label: {
                        HStack {
                            Image(systemName: "camera.viewfinder")
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("AI 拍照识别热量")
                                    .font(.subheadline.bold())
                                Text("拍餐盘自动估算千卡与蛋白/碳水/脂肪")
                                    .font(.caption2)
                                    .opacity(0.8)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                        }
                        .padding(14)
                        .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                        .foregroundColor(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Meal Picker + Search
                    VStack(spacing: 10) {
                        Picker("餐次", selection: $selectedCategory) {
                            ForEach(MealCategory.allCases) { c in
                                Text(c.rawValue).tag(c)
                            }
                        }
                        .pickerStyle(.segmented)

                        HStack {
                            TextField("搜索常见健身食物...", text: $searchText)
                                .padding(10)
                                .background(Color(white: 0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            Button("自定义") { showCustomSheet = true }
                                .font(.subheadline.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color(white: 0.18))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(filteredPresets) { preset in
                                Button {
                                    addFood(preset)
                                } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(preset.name).font(.caption.bold()).foregroundColor(.white).lineLimit(1)
                                        Text("\(Int(preset.kcal))kcal · 蛋\(Int(preset.protein)) 碳\(Int(preset.carbs))")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                                    .background(Color(white: 0.14))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // Logged Meals
                    ForEach(MealCategory.allCases) { cat in
                        let items = dayEntries.filter { $0.category == cat }
                        if !items.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(cat.rawValue).font(.subheadline.bold()).foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(Int(round(items.reduce(0) { $0 + $1.kcal }))) kcal")
                                        .font(.caption.bold())
                                        .foregroundColor(.secondary)
                                }
                                ForEach(items) { item in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name).font(.subheadline)
                                            Text("\(Int(round(item.kcal))) kcal · 蛋\(Int(item.protein))g / 碳\(Int(item.carbs))g / 脂\(Int(item.fat))g")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Button {
                                            store.mealEntries.removeAll { $0.id == item.id }
                                            store.save()
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.top, 4)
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
            .navigationTitle("饮食与营养")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("复制昨日") {
                        let n = store.copyYesterdayMeals(to: selectedDate)
                        copyFeedback = n > 0 ? "已一键复制昨日 \(n) 条饮食记录" : "昨日暂无饮食记录可复制"
                    }
                    .font(.caption.bold())
                    .tint(.cyan)
                }
            }
            .sheet(isPresented: $showCustomSheet) {
                CustomFoodSheet(dateKey: dateKey, category: selectedCategory)
            }
            .sheet(isPresented: $showPhotoScanner) {
                PhotoCalorieSheet(dateKey: dateKey, category: selectedCategory)
            }
        }
    }

    private func addFood(_ preset: FoodPreset) {
        let entry = MealEntry(
            dateKey: dateKey,
            category: selectedCategory,
            name: preset.name,
            kcal: preset.kcal,
            protein: preset.protein,
            carbs: preset.carbs,
            fat: preset.fat
        )
        store.mealEntries.append(entry)
        store.save()
    }

    private func summaryCol(_ title: String, _ val: String, _ unit: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            Text(val + unit).font(.subheadline.bold()).foregroundColor(color).monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }
}

struct CustomFoodSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    let dateKey: String
    @State var category: MealCategory
    @State private var name = ""
    @State private var kcal = 250.0
    @State private var protein = 25.0
    @State private var carbs = 20.0
    @State private var fat = 8.0

    var body: some View {
        NavigationStack {
            Form {
                TextField("食物名称", text: $name)
                Picker("餐次", selection: $category) {
                    ForEach(MealCategory.allCases) { c in Text(c.rawValue).tag(c) }
                }
                HStack { Text("热量 (kcal)"); Spacer(); TextField("", value: $kcal, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                HStack { Text("蛋白质 (g)"); Spacer(); TextField("", value: $protein, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                HStack { Text("碳水 (g)"); Spacer(); TextField("", value: $carbs, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
                HStack { Text("脂肪 (g)"); Spacer(); TextField("", value: $fat, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing) }
            }
            .navigationTitle("添加自定义食物")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("添加") {
                        store.mealEntries.append(MealEntry(
                            dateKey: dateKey,
                            category: category,
                            name: name.isEmpty ? "自定义食物" : name,
                            kcal: kcal,
                            protein: protein,
                            carbs: carbs,
                            fat: fat
                        ))
                        store.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
