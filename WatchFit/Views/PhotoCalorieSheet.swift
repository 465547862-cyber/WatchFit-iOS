import SwiftUI
import PhotosUI

struct PhotoCalorieSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    let dateKey: String
    @State var category: MealCategory

    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var showCamera = false
    @State private var isAnalyzing = false
    @State private var errorMessage: String? = nil

    // Editable recognized fields
    @State private var recognizedName = ""
    @State private var recognizedDetails = ""
    @State private var kcal: Double = 0
    @State private var protein: Double = 0
    @State private var carbs: Double = 0
    @State private var fat: Double = 0
    @State private var hasResult = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Image Preview
                    if let img = selectedImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 46))
                                .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                            Text("拍一张餐盘照片，AI 自动识别热量与三大营养素")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .background(Color(white: 0.11))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Camera / Library Buttons
                    HStack(spacing: 12) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("直接拍照", systemImage: "camera.fill")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("从相册选", systemImage: "photo.on.rectangle")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color(white: 0.16))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    if isAnalyzing {
                        HStack(spacing: 10) {
                            ProgressView().tint(.cyan)
                            Text("AI 正在识别食材与估算克数...").font(.subheadline).foregroundColor(.cyan)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity)
                        .background(Color.cyan.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if let err = errorMessage {
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.orange.opacity(0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if hasResult {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("AI 识别结果（可微调）").font(.headline)
                            if !recognizedDetails.isEmpty {
                                Text(recognizedDetails)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            TextField("食物名称", text: $recognizedName)
                                .padding(10)
                                .background(Color(white: 0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                            Picker("餐次", selection: $category) {
                                ForEach(MealCategory.allCases) { c in Text(c.rawValue).tag(c) }
                            }
                            .pickerStyle(.segmented)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                numField("热量 (kcal)", value: $kcal)
                                numField("蛋白质 (g)", value: $protein)
                                numField("碳水 (g)", value: $carbs)
                                numField("脂肪 (g)", value: $fat)
                            }

                            Button("一键记入今日饮食") {
                                store.mealEntries.append(MealEntry(
                                    dateKey: dateKey,
                                    category: category,
                                    name: recognizedName.isEmpty ? "拍照识别餐食" : recognizedName,
                                    kcal: kcal,
                                    protein: protein,
                                    carbs: carbs,
                                    fat: fat
                                ))
                                store.save()
                                dismiss()
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color(red: 0.57, green: 0.91, blue: 0.16))
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(16)
                        .background(Color(white: 0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("AI 拍照识别热量")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        selectedImage = img
                        await runAnalysis(on: img)
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraPickerView { img in
                    selectedImage = img
                    Task { await runAnalysis(on: img) }
                }
            }
        }
    }

    private func runAnalysis(on image: UIImage) async {
        isAnalyzing = true
        errorMessage = nil
        hasResult = false
        defer { isAnalyzing = false }
        do {
            let res = try await FoodVisionAnalyzer.shared.analyze(image: image)
            recognizedName = res.name
            recognizedDetails = res.details ?? ""
            kcal = round(res.kcal)
            protein = (res.protein * 10).rounded() / 10
            carbs = (res.carbs * 10).rounded() / 10
            fat = (res.fat * 10).rounded() / 10
            hasResult = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func numField(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            TextField("", value: value, format: .number)
                .keyboardType(.decimalPad)
                .padding(9)
                .background(Color(white: 0.16))
                .clipShape(RoundedRectangle(cornerRadius: 9))
        }
    }
}

struct CameraPickerView: UIViewControllerRepresentable {
    var onPicked: (UIImage) -> Void
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPickerView
        init(_ parent: CameraPickerView) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.onPicked(img)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
