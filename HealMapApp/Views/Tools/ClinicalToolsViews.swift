import SwiftUI

// MARK: - Symptom Checker View
public struct SymptomCheckerView: View {
    @EnvironmentObject private var locationManager: LocationManager
    @EnvironmentObject private var appState: AppState

    @State private var query = ""
    @State private var selectedPresets: Set<String> = []
    @State private var result: SymptomCheckResult?
    @State private var rankedHospitals: [Hospital] = []
    @State private var isChecking = false
    @State private var errorMessage: String?

    private let presets = ["chest pain", "breathless", "fever", "cough", "rash", "bone", "headache", "vomiting"]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Select or describe symptoms to identify specialists and ranked emergency centers.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 8) {
                    ForEach(presets, id: \.self) { p in
                        let active = selectedPresets.contains(p)
                        Button {
                            if active { selectedPresets.remove(p) } else { selectedPresets.insert(p) }
                        } label: {
                            Text(p.capitalized)
                                .font(.caption.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(active ? Color.healTeal : Color(.secondarySystemGroupedBackground))
                                .foregroundStyle(active ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }
                }

                TextField("Describe additional symptoms...", text: $query, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    Task { await analyze() }
                } label: {
                    HStack {
                        if isChecking { ProgressView().tint(.white) }
                        Text("Analyze Symptoms")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.healTeal)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(isChecking)

                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red).font(.footnote)
                }

                if let res = result {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(res.condition)
                                .font(.title3.weight(.bold))
                            Spacer()
                            StatusBadge(text: "Risk: \(res.risk)", color: colorForSeverity(res.risk))
                        }
                        Text("Recommended Specialist: \(res.specialist)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.healTeal)
                        Text(res.advice)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if !rankedHospitals.isEmpty {
                        Text("Recommended Clinics")
                            .font(.headline.weight(.bold))
                        ForEach(rankedHospitals.prefix(4)) { hosp in
                            NavigationLink {
                                HospitalDetailView(hospitalId: hosp.id)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(hosp.name).font(.subheadline.weight(.bold))
                                        Text("\(String(format: "%.1f", hosp.distance ?? 0)) km • ~\(hosp.travelTimeMins ?? 5) min")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    StatusBadge(text: "\(hosp.score ?? 80) pts", color: .healTeal)
                                }
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Symptom Checker")
    }

    private func analyze() async {
        let combined = (Array(selectedPresets) + [query]).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.joined(separator: ", ")
        guard !combined.isEmpty else {
            errorMessage = "Please select or enter at least one symptom."
            return
        }
        isChecking = true
        errorMessage = nil
        do {
            let res = try await APIClient.shared.checkSymptoms(combined)
            self.result = res
            self.rankedHospitals = try await APIClient.shared.getRecommendedHospitals(
                lat: locationManager.latitude,
                lng: locationManager.longitude,
                specialist: res.specialist
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isChecking = false
    }
}

// MARK: - AI Health Assistant View
public struct HealthAssistantView: View {
    @EnvironmentObject private var localization: LocalizationManager

    @State private var messages: [ChatMessage] = []
    @State private var draft = ""
    @State private var isSending = false

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(messages) { msg in
                        HStack {
                            if msg.sender == "user" { Spacer() }
                            Text(msg.message)
                                .font(.subheadline)
                                .padding(12)
                                .background(msg.sender == "user" ? Color.healTeal : Color(.secondarySystemGroupedBackground))
                                .foregroundStyle(msg.sender == "user" ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            if msg.sender != "user" { Spacer() }
                        }
                    }
                }
                .padding()
            }

            Divider()

            HStack(spacing: 10) {
                TextField("Ask about wound care in English or Tamil...", text: $draft)
                    .padding(10)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    Task { await send() }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .padding(10)
                        .background(Color.healTeal)
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                }
                .disabled(isSending || draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("AI Health Assistant")
        .task {
            messages = (try? await APIClient.shared.getChatHistory()) ?? []
        }
    }

    private func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        isSending = true
        _ = try? await APIClient.shared.sendChatMessage(message: text, language: localization.language)
        messages = (try? await APIClient.shared.getChatHistory()) ?? messages
        isSending = false
    }
}

// MARK: - Admin Control Cockpit View
public struct AdminRegistryView: View {
    @State private var tab = 0
    @State private var scans: [AdminAssessmentItem] = []
    @State private var patientLogs: [AdminPatientLogItem] = []
    @State private var appointments: [AdminAppointmentItem] = []
    @State private var errorMessage: String?

    public init() {}

    public var body: some View {
        VStack {
            Picker("Registry", selection: $tab) {
                Text("Patient Logs (\(patientLogs.count))").tag(0)
                Text("Appointments (\(appointments.count))").tag(1)
                Text("Wound Scans (\(scans.count))").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote).padding()
            }

            List {
                if tab == 0 {
                    ForEach(patientLogs) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("\(item.username): \(item.title)")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                StatusBadge(text: item.severity, color: colorForSeverity(item.severity))
                            }
                            Text("\(item.category) • Pain \(item.painLevel)/10")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(item.notes).font(.caption)
                        }
                    }
                } else if tab == 1 {
                    ForEach(appointments) { appt in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("\(appt.username ?? "User") → \(appt.doctorName ?? "")")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                StatusBadge(text: appt.status, color: colorForSeverity(appt.status))
                            }
                            Text("\(appt.hospitalName ?? "Clinic") • \(appt.date) \(appt.time)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    ForEach(scans) { scan in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("\(scan.username): \(scan.woundTypeEn ?? "Scan")")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                StatusBadge(text: scan.severity, color: colorForSeverity(scan.severity))
                            }
                            Text("Est. \(scan.healingDays) days • Infection \(Int((scan.infectionProbability ?? 0.1) * 100))%")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Admin Cockpit")
        .task {
            do {
                async let s = APIClient.shared.getAdminHistory()
                async let l = APIClient.shared.getAdminPatientLogs()
                async let a = APIClient.shared.getAdminAppointments()
                let (sRes, lRes, aRes) = try await (s, l, a)
                scans = sRes
                patientLogs = lRes
                appointments = aRes
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
