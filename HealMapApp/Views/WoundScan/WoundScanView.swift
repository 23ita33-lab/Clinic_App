import SwiftUI
import PhotosUI
import UIKit

public struct WoundScanView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var selectedImage: UIImage?
    @State private var showCameraPicker = false
    @State private var symptomsText = ""
    @State private var selectedChips: Set<String> = []
    @State private var latestAssessment: Assessment?
    @State private var isAnalyzing = false
    @State private var errorMessage: String?

    private let symptomOptions = ["Bleeding", "Swelling", "Pus / Discharge", "Burn / Blister", "Diabetic Foot", "Fever"]

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Image Capture Card
                    VStack(spacing: 12) {
                        if let image = selectedImage {
                            ZStack {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 220)
                                    .clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 14))

                                // Same-Angle Alignment Guide
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                                    .foregroundStyle(.white.opacity(0.8))
                                    .padding(18)

                                // Simulated Danger-Zone Marker when assessed
                                if latestAssessment != nil {
                                    Circle()
                                        .stroke(Color.red, lineWidth: 3)
                                        .background(Circle().fill(Color.red.opacity(0.2)))
                                        .frame(width: 56, height: 56)
                                        .offset(x: -14, y: -8)
                                }
                            }
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 46))
                                    .foregroundStyle(Color.healTeal)
                                Text("Capture or Upload Wound Image")
                                    .font(.headline)
                                Text("Keep camera 15cm away with steady lighting")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                            .background(Color.healTeal.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                    .foregroundStyle(Color.healTeal.opacity(0.5))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        HStack(spacing: 12) {
                            Button {
                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                    showCameraPicker = true
                                } else {
                                    errorMessage = "Camera is unavailable on Simulator. Use Photo Library."
                                }
                            } label: {
                                Label("Camera", systemImage: "camera.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.healTeal)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label("Photo Library", systemImage: "photo.on.rectangle")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.healTeal.opacity(0.14))
                                    .foregroundStyle(Color.healTeal)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Symptoms Selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Reported Symptoms")
                            .font(.headline.weight(.bold))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(symptomOptions, id: \.self) { opt in
                                    let active = selectedChips.contains(opt)
                                    Button {
                                        if active { selectedChips.remove(opt) } else { selectedChips.insert(opt) }
                                    } label: {
                                        Text(opt)
                                            .font(.caption.weight(.semibold))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(active ? Color.healTeal : Color(.secondarySystemGroupedBackground))
                                            .foregroundStyle(active ? .white : .primary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        TextField("Additional symptom notes (English or Tamil)...", text: $symptomsText, axis: .vertical)
                            .lineLimit(2...4)
                            .padding(10)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.red)
                    }

                    Button {
                        Task { await runAssessment() }
                    } label: {
                        HStack {
                            if isAnalyzing { ProgressView().tint(.white) }
                            Text(isAnalyzing ? "Analyzing Wound..." : "Run AI Wound Triage")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedImageData == nil ? Color.gray : Color.healTeal)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(selectedImageData == nil || isAnalyzing)

                    // Assessment Result
                    if let result = latestAssessment {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(localization.language == "ta" ? (result.woundTypeTa ?? result.woundTypeEn ?? "Wound") : (result.woundTypeEn ?? "Wound"))
                                    .font(.title3.weight(.bold))
                                Spacer()
                                StatusBadge(text: result.severity, color: colorForSeverity(result.severity))
                            }

                            HStack(spacing: 10) {
                                MetricPill(icon: "calendar.badge.clock", title: "Est. Healing", value: "~\(result.healingDays) days")
                                MetricPill(icon: "checkmark.seal", title: "AI Confidence", value: "\(Int((result.confidenceScore ?? 0.9) * 100))%", tint: .healEmerald)
                                MetricPill(icon: "allergens", title: "Infection Risk", value: "\(Int((result.infectionProbability ?? 0.1) * 100))%", tint: .orange)
                            }

                            Text("First Aid & Care Instructions")
                                .font(.subheadline.weight(.bold))

                            Text(cleanHTML(localization.language == "ta" ? (result.remediesTa ?? result.remediesEn ?? "") : (result.remediesEn ?? "")))
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 10) {
                                Button {
                                    appState.selectedTab = 1
                                } label: {
                                    Label("Book Clinic", systemImage: "calendar.badge.plus")
                                        .font(.caption.weight(.bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(Color.healTeal)
                                        .foregroundStyle(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }

                                Button {
                                    appState.selectedTab = 2
                                } label: {
                                    Label("Save to Log", systemImage: "list.clipboard")
                                        .font(.caption.weight(.bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(Color.healIndigo)
                                        .foregroundStyle(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Scan History
                    if !appState.assessments.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recent Wound Scans")
                                .font(.headline.weight(.bold))
                            ForEach(appState.assessments.prefix(5)) { scan in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(localization.language == "ta" ? (scan.woundTypeTa ?? scan.woundTypeEn ?? "Scan") : (scan.woundTypeEn ?? "Scan"))
                                            .font(.subheadline.weight(.semibold))
                                        Text("Est. \(scan.healingDays) days • \(String(scan.createdAt.prefix(10)))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    StatusBadge(text: scan.severity, color: colorForSeverity(scan.severity))
                                }
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(localization.t("woundScan"))
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImg = UIImage(data: data) {
                        self.selectedImage = uiImg
                        self.selectedImageData = uiImg.jpegData(compressionQuality: 0.85) ?? data
                    }
                }
            }
            .sheet(isPresented: $showCameraPicker) {
                CameraImagePicker { uiImg in
                    self.selectedImage = uiImg
                    self.selectedImageData = uiImg.jpegData(compressionQuality: 0.85)
                }
            }
        }
    }

    private func runAssessment() async {
        guard let data = selectedImageData else { return }
        isAnalyzing = true
        errorMessage = nil
        let combined = (Array(selectedChips) + [symptomsText]).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.joined(separator: ", ")

        do {
            let result = try await APIClient.shared.assessWound(imageData: data, symptoms: combined.isEmpty ? nil : combined)
            self.latestAssessment = result
            self.appState.assessments = (try? await APIClient.shared.getWoundHistory()) ?? appState.assessments
            await appState.refreshPatientLogs()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isAnalyzing = false
    }

    private func cleanHTML(_ raw: String) -> String {
        raw.replacingOccurrences(of: "<li>", with: "• ")
            .replacingOccurrences(of: "</li>", with: "\n")
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct CameraImagePicker: UIViewControllerRepresentable {
    let onPicked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraImagePicker
        init(_ parent: CameraImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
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
