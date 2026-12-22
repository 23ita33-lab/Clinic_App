import SwiftUI

// MARK: - HIGHLIGHTED SEGMENT 2: Patient Log & Clinical Vitals Hub
public struct PatientLogView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager

    @State private var activeSubTab: Int = 0 // 0 = Patient Logs, 1 = Unified Clinical Timeline
    @State private var selectedCategory: String = "All"
    @State private var showAddLogSheet: Bool = false

    private let categories = ["All", "Wound Care", "Vitals", "Symptoms", "Medication", "Clinic Visit"]

    public init() {}

    private var filteredLogs: [PatientLogEntry] {
        if selectedCategory == "All" {
            return appState.patientLogs
        }
        return appState.patientLogs.filter { $0.category == selectedCategory }
    }

    private var doctorReadyReportText: String {
        var lines: [String] = [
            "=== HEALMAP DOCTOR-READY PATIENT LOG REPORT ===",
            "Patient: \(appState.currentUser?.username ?? "Patient")",
            "Total Clinical Logs: \(appState.logSummary?.totalLogs ?? appState.patientLogs.count)",
            "Average Pain Score: \(String(format: "%.1f", appState.logSummary?.avgPainLevel ?? 0))/10",
            "Active Clinic Appointments: \(appState.appointments.count)",
            "",
            "--- RECENT PATIENT LOGS ---"
        ]
        for log in appState.patientLogs.prefix(10) {
            lines.append("• [\(log.severity)] \(log.title) (\(log.category)) | Pain: \(log.painLevel)/10 | BP: \(log.bloodPressure ?? "-") | Temp: \(log.temperatureC.map { "\($0)°C" } ?? "-")")
            lines.append("  Notes: \(log.notes)")
        }
        lines.append("")
        lines.append("--- CLINIC APPOINTMENTS ---")
        for appt in appState.appointments {
            lines.append("• \(appt.date) \(appt.time) — \(appt.doctorName ?? appt.doctorId) @ \(appt.hospitalName ?? "Clinic") [\(appt.status)]")
        }
        return lines.joined(separator: "\n")
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Highlighted Header Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("PATIENT LOG & VITALS", systemImage: "list.clipboard.fill")
                                .font(.caption.weight(.heavy))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Capsule())
                            Spacer()
                            Button {
                                showAddLogSheet = true
                            } label: {
                                Label("New Log", systemImage: "plus")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(.white)
                                    .foregroundStyle(Color.healIndigo)
                                    .clipShape(Capsule())
                            }
                        }

                        Text(localization.language == "ta"
                             ? "தினசரி நோயாளி பதிவு & மருத்துவ அறிக்கை"
                             : "Daily Patient Logs, Vitals & Timeline")
                            .font(.title3.weight(.bold))

                        HStack(spacing: 10) {
                            MetricPill(
                                icon: "doc.text.fill",
                                title: "Logs",
                                value: "\(appState.logSummary?.totalLogs ?? appState.patientLogs.count)",
                                tint: .healIndigo
                            )
                            MetricPill(
                                icon: "exclamationmark.triangle.fill",
                                title: "Urgent",
                                value: "\(appState.logSummary?.urgentLogs ?? 0)",
                                tint: .red
                            )
                            MetricPill(
                                icon: "waveform.path.ecg",
                                title: "Avg Pain",
                                value: "\(String(format: "%.1f", appState.logSummary?.avgPainLevel ?? 0))/10",
                                tint: .orange
                            )
                        }
                    }
                    .padding(16)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(
                            colors: [Color.healIndigo, Color(red: 0.14, green: 0.21, blue: 0.54)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Doctor-Ready Export Action
                    ShareLink(item: doctorReadyReportText) {
                        HStack {
                            Image(systemName: "square.and.arrow.up.fill")
                            Text(localization.t("shareReport"))
                                .font(.subheadline.weight(.bold))
                            Spacer()
                            Text("Doctor Summary")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Mode Switcher: Logs vs Unified Timeline
                    Picker("View", selection: $activeSubTab) {
                        Text(localization.t("dailyLogs")).tag(0)
                        Text(localization.t("unifiedTimeline")).tag(1)
                    }
                    .pickerStyle(.segmented)

                    if activeSubTab == 0 {
                        // Category Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(categories, id: \.self) { cat in
                                    Button {
                                        selectedCategory = cat
                                    } label: {
                                        Text(cat)
                                            .font(.caption.weight(.semibold))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(selectedCategory == cat ? Color.healIndigo : Color(.secondarySystemGroupedBackground))
                                            .foregroundStyle(selectedCategory == cat ? .white : .primary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        if filteredLogs.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "note.text.badge.plus")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                Text("No patient logs recorded in this category yet.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Button("Add Patient Log") {
                                    showAddLogSheet = true
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        } else {
                            ForEach(filteredLogs) { log in
                                patientLogCard(log)
                            }
                        }
                    } else {
                        // Unified Clinical Timeline (Logs + Scans + Appointments)
                        let items = appState.logSummary?.timeline ?? []
                        if items.isEmpty {
                            Text("No timeline records available.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(items) { item in
                                timelineRow(item)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(localization.t("patientLog"))
            .refreshable {
                await appState.refreshPatientLogs()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddLogSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showAddLogSheet) {
                AddPatientLogSheet()
            }
        }
    }

    private func patientLogCard(_ log: PatientLogEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(log.title)
                        .font(.headline)
                    Text("\(log.category) • \(String(log.loggedAt.prefix(16)).replacingOccurrences(of: "T", with: " "))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                StatusBadge(text: log.severity, color: colorForSeverity(log.severity))
            }

            // Vitals Strip
            HStack(spacing: 10) {
                vitalChip(icon: "bolt.heart.fill", text: "Pain \(log.painLevel)/10")
                if let temp = log.temperatureC {
                    vitalChip(icon: "thermometer.medium", text: String(format: "%.1f°C", temp))
                }
                if let bp = log.bloodPressure, !bp.isEmpty {
                    vitalChip(icon: "heart.fill", text: "BP \(bp)")
                }
                if let sugar = log.bloodSugarMgdl {
                    vitalChip(icon: "drop.fill", text: "\(sugar) mg/dL")
                }
            }

            Text(log.notes)
                .font(.subheadline)
                .foregroundStyle(.primary)

            HStack {
                if let linked = log.linkedAppointmentId {
                    Label("Linked Visit: \(linked)", systemImage: "link")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.healTeal)
                }
                Spacer()
                Button(role: .destructive) {
                    Task {
                        try? await APIClient.shared.deletePatientLog(id: log.id)
                        await appState.refreshPatientLogs()
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func vitalChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(Color.healIndigo)
            Text(text)
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.healIndigo.opacity(0.1))
        .clipShape(Capsule())
    }

    private func timelineRow(_ item: ClinicalTimelineItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconForTimelineType(item.recordType))
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(colorForSeverity(item.severity))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.title)
                        .font(.subheadline.weight(.bold))
                    Spacer()
                    StatusBadge(text: item.severity, color: colorForSeverity(item.severity))
                }
                Text(item.subtitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Text(item.notes)
                    .font(.caption)
                    .foregroundStyle(.primary)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func iconForTimelineType(_ type: String) -> String {
        switch type {
        case "wound_scan": return "camera.viewfinder"
        case "clinic_appointment": return "calendar.badge.clock"
        default: return "list.clipboard.fill"
        }
    }
}

public struct AddPatientLogSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var category = "Wound Care"
    @State private var severity = "Normal"
    @State private var painLevel: Double = 3
    @State private var temperatureText = "36.8"
    @State private var bpText = "120/80"
    @State private var sugarText = ""
    @State private var notes = ""
    @State private var linkedAppointmentId = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private let categories = ["Wound Care", "Vitals", "Symptoms", "Medication", "Clinic Visit"]
    private let severities = ["Normal", "Attention", "Urgent"]

    public init() {}

    public var body: some View {
        NavigationStack {
            Form {
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red).font(.footnote)
                }

                Section("Log Entry Summary") {
                    TextField("Title (e.g. Evening Dressing Change)", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("Severity", selection: $severity) {
                        ForEach(severities, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Vitals & Pain Telemetry") {
                    VStack(alignment: .leading) {
                        Text("Pain Score: \(Int(painLevel)) / 10")
                            .font(.subheadline.weight(.semibold))
                        Slider(value: $painLevel, in: 1...10, step: 1)
                    }
                    TextField("Temperature (°C, optional)", text: $temperatureText)
                        .keyboardType(.decimalPad)
                    TextField("Blood Pressure (e.g. 120/80)", text: $bpText)
                    TextField("Blood Sugar mg/dL (optional)", text: $sugarText)
                        .keyboardType(.numberPad)
                }

                if !appState.appointments.isEmpty {
                    Section("Link to Clinic Appointment") {
                        Picker("Clinic Visit", selection: $linkedAppointmentId) {
                            Text("None").tag("")
                            ForEach(appState.appointments) { appt in
                                Text("\(appt.date) — \(appt.doctorName ?? appt.doctorId)").tag(appt.id)
                            }
                        }
                    }
                }

                Section("Clinical Notes") {
                    TextField("Describe redness, swelling, medication taken, or observations...", text: $notes, axis: .vertical)
                        .lineLimit(4...7)
                }
            }
            .navigationTitle("New Patient Log")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await save() }
                    } label: {
                        if isSubmitting { ProgressView() } else { Text("Save Log") }
                    }
                    .disabled(isSubmitting || title.trimmingCharacters(in: .whitespaces).isEmpty || notes.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() async {
        isSubmitting = true
        errorMessage = nil
        do {
            _ = try await APIClient.shared.createPatientLog(
                PatientLogCreateRequest(
                    title: title,
                    category: category,
                    severity: severity,
                    painLevel: Int(painLevel),
                    temperatureC: Double(temperatureText),
                    bloodPressure: bpText.isEmpty ? nil : bpText,
                    bloodSugarMgdl: Int(sugarText),
                    notes: notes,
                    linkedAppointmentId: linkedAppointmentId.isEmpty ? nil : linkedAppointmentId
                )
            )
            await appState.refreshPatientLogs()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}
