import SwiftUI
import UIKit

// MARK: - HIGHLIGHTED SEGMENT 1: Clinic Appointment Hub
public struct ClinicAppointmentView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager

    @State private var selectedFilter: String = "All"
    @State private var showBookSheet: Bool = false
    @State private var preselectedHospitalId: String?
    @State private var preselectedDoctorId: String?
    @State private var actionError: String?

    private let filters = ["All", "Confirmed", "Pending", "Completed", "Cancelled"]

    public init() {}

    private var filteredAppointments: [ClinicAppointment] {
        if selectedFilter == "All" {
            return appState.appointments
        }
        return appState.appointments.filter { $0.status.caseInsensitiveCompare(selectedFilter) == .orderedSame }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Featured Banner
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label("CLINIC APPOINTMENT HUB", systemImage: "calendar.badge.clock")
                                .font(.caption.weight(.heavy))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Capsule())
                            Spacer()
                            Button {
                                preselectedHospitalId = nil
                                preselectedDoctorId = nil
                                showBookSheet = true
                            } label: {
                                Label("Book New", systemImage: "plus")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(.white)
                                    .foregroundStyle(Color.healTeal)
                                    .clipShape(Capsule())
                            }
                        }

                        Text(localization.language == "ta"
                             ? "சிறப்பு மருத்துவர் மற்றும் கிளினிக் சந்திப்புகள்"
                             : "Specialist Clinic Visits & Schedules")
                            .font(.title3.weight(.bold))

                        HStack(spacing: 10) {
                            MetricPill(
                                icon: "checkmark.seal.fill",
                                title: "Confirmed",
                                value: "\(appState.appointments.filter { $0.status == "Confirmed" }.count)",
                                tint: .healEmerald
                            )
                            MetricPill(
                                icon: "clock.fill",
                                title: "Pending",
                                value: "\(appState.appointments.filter { $0.status == "Pending" }.count)",
                                tint: .orange
                            )
                            MetricPill(
                                icon: "stethoscope",
                                title: "Doctors",
                                value: "\(appState.doctors.count)",
                                tint: .healTeal
                            )
                        }
                    }
                    .padding(16)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(colors: [.healTeal, .healDeepTeal], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Status Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filters, id: \.self) { filter in
                                Button {
                                    selectedFilter = filter
                                } label: {
                                    Text(filter)
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(selectedFilter == filter ? Color.healTeal : Color(.secondarySystemGroupedBackground))
                                        .foregroundStyle(selectedFilter == filter ? .white : .primary)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    // Available Specialists Quick-Book Carousel
                    if !appState.doctors.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Available Specialists")
                                .font(.headline.weight(.bold))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(appState.doctors) { doc in
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Image(systemName: "person.circle.fill")
                                                    .font(.title2)
                                                    .foregroundStyle(Color.healTeal)
                                                Spacer()
                                                StatusBadge(text: doc.onlineStatus ? "Available" : "Offline", color: doc.onlineStatus ? .healEmerald : .gray)
                                            }
                                            Text(localization.language == "ta" ? doc.nameTa : doc.name)
                                                .font(.subheadline.weight(.bold))
                                                .lineLimit(1)
                                            Text(localization.language == "ta" ? doc.specialtyTa : doc.specialty)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                            Text("\(doc.qualification ?? "MD") • ⭐ \(String(format: "%.1f", doc.rating))")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                            Button {
                                                preselectedHospitalId = doc.hospitalId
                                                preselectedDoctorId = doc.id
                                                showBookSheet = true
                                            } label: {
                                                Text("Book Slot")
                                                    .font(.caption.weight(.bold))
                                                    .frame(maxWidth: .infinity)
                                                    .padding(.vertical, 6)
                                                    .background(Color.healTeal)
                                                    .foregroundStyle(.white)
                                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                            }
                                        }
                                        .padding(12)
                                        .frame(width: 210)
                                        .background(Color(.secondarySystemGroupedBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                    }
                                }
                            }
                        }
                    }

                    // Appointment Cards
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Your Clinic Appointments")
                            .font(.headline.weight(.bold))

                        if filteredAppointments.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                Text("No \(selectedFilter == "All" ? "" : selectedFilter.lowercased() + " ")clinic appointments.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Button("Schedule Clinic Visit") {
                                    showBookSheet = true
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        } else {
                            ForEach(filteredAppointments) { appt in
                                appointmentCard(appt)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(localization.t("clinicAppointments"))
            .refreshable {
                await appState.refreshAppointments()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        preselectedHospitalId = nil
                        preselectedDoctorId = nil
                        showBookSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showBookSheet) {
                BookAppointmentSheet(
                    initialHospitalId: preselectedHospitalId,
                    initialDoctorId: preselectedDoctorId
                )
            }
            .alert("Appointment Error", isPresented: Binding(
                get: { actionError != nil },
                set: { if !$0 { actionError = nil } }
            )) {
                Button("OK", role: .cancel) { actionError = nil }
            } message: {
                Text(actionError ?? "Unknown error")
            }
        }
    }

    private func appointmentCard(_ appt: ClinicAppointment) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(appt.doctorName ?? appt.doctorId)
                        .font(.headline)
                    Text(appt.doctorSpecialty ?? "Specialist Consultation")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.healTeal)
                }
                Spacer()
                StatusBadge(text: appt.status, color: colorForSeverity(appt.status))
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Label("\(appt.hospitalName ?? "HealMap Partner Clinic")\(appt.hospitalCity.map { " • \($0)" } ?? "")", systemImage: "building.2.fill")
                    .font(.subheadline)
                Label("\(appt.date) at \(appt.time)", systemImage: "calendar")
                    .font(.subheadline.weight(.medium))
                if let reason = appt.reason, !reason.isEmpty {
                    Label(reason, systemImage: "text.bubble.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let notes = appt.notes, !notes.isEmpty {
                    Text("Notes: \(notes)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                if let phone = appt.hospitalContact {
                    Button {
                        if let url = URL(string: "tel://\(phone.filter { $0.isNumber || $0 == "+" })") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Call Clinic", systemImage: "phone.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.healTeal.opacity(0.12))
                            .foregroundStyle(Color.healTeal)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                if appt.status == "Pending" || appt.status == "Confirmed" {
                    Button {
                        Task {
                            do {
                                _ = try await APIClient.shared.updateAppointment(
                                    id: appt.id,
                                    payload: AppointmentUpdateRequest(date: nil, time: nil, reason: nil, notes: nil, status: "Completed")
                                )
                                await appState.refreshAppointments()
                            } catch {
                                actionError = error.localizedDescription
                            }
                        }
                    } label: {
                        Label("Mark Visited", systemImage: "checkmark")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.healEmerald.opacity(0.14))
                            .foregroundStyle(.healEmerald)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Button {
                        Task {
                            do {
                                _ = try await APIClient.shared.updateAppointment(
                                    id: appt.id,
                                    payload: AppointmentUpdateRequest(date: nil, time: nil, reason: nil, notes: nil, status: "Cancelled")
                                )
                                await appState.refreshAppointments()
                            } catch {
                                actionError = error.localizedDescription
                            }
                        }
                    } label: {
                        Text("Cancel")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.orange.opacity(0.14))
                            .foregroundStyle(.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                Spacer()

                Button(role: .destructive) {
                    Task {
                        do {
                            try await APIClient.shared.deleteAppointment(id: appt.id)
                            await appState.refreshAppointments()
                        } catch {
                            actionError = error.localizedDescription
                        }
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
}

public struct BookAppointmentSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    public let initialHospitalId: String?
    public let initialDoctorId: String?

    @State private var selectedHospitalId: String = ""
    @State private var selectedDoctorId: String = ""
    @State private var selectedDate = Date()
    @State private var selectedTime = "10:00 AM"
    @State private var reason = "Wound Follow-up & Consultation"
    @State private var notes = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private let timeSlots = ["09:00 AM", "10:00 AM", "11:30 AM", "02:00 PM", "03:30 PM", "05:00 PM"]

    public init(initialHospitalId: String? = nil, initialDoctorId: String? = nil) {
        self.initialHospitalId = initialHospitalId
        self.initialDoctorId = initialDoctorId
    }

    private var filteredDoctors: [Doctor] {
        if selectedHospitalId.isEmpty {
            return appState.doctors
        }
        let docs = appState.doctors.filter { $0.hospitalId == selectedHospitalId }
        return docs.isEmpty ? appState.doctors : docs
    }

    public var body: some View {
        NavigationStack {
            Form {
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red).font(.footnote)
                }

                Section("Select Clinic & Specialist") {
                    Picker("Hospital / Clinic", selection: $selectedHospitalId) {
                        Text("All Clinics").tag("")
                        ForEach(appState.hospitals) { hosp in
                            Text("\(hosp.name) (\(hosp.city))").tag(hosp.id)
                        }
                    }
                    .onChange(of: selectedHospitalId) { _, _ in
                        if !filteredDoctors.contains(where: { $0.id == selectedDoctorId }) {
                            selectedDoctorId = filteredDoctors.first?.id ?? ""
                        }
                    }

                    Picker("Doctor", selection: $selectedDoctorId) {
                        ForEach(filteredDoctors) { doc in
                            Text("\(doc.name) — \(doc.specialty)").tag(doc.id)
                        }
                    }
                }

                Section("Visit Schedule") {
                    DatePicker("Appointment Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)

                    Picker("Time Slot", selection: $selectedTime) {
                        ForEach(timeSlots, id: \.self) { slot in
                            Text(slot).tag(slot)
                        }
                    }
                }

                Section("Clinical Reason") {
                    TextField("Reason for visit", text: $reason)
                    TextField("Additional notes for doctor (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle("Book Clinic Visit")
            .onAppear {
                selectedHospitalId = initialHospitalId ?? ""
                if let initialDoctorId,
                   filteredDoctors.contains(where: { $0.id == initialDoctorId }) {
                    selectedDoctorId = initialDoctorId
                } else {
                    selectedDoctorId = filteredDoctors.first?.id ?? ""
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await book() }
                    } label: {
                        if isSubmitting { ProgressView() } else { Text("Confirm") }
                    }
                    .disabled(isSubmitting || selectedDoctorId.isEmpty)
                }
            }
        }
    }

    private func book() async {
        isSubmitting = true
        errorMessage = nil
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: selectedDate)

        do {
            _ = try await APIClient.shared.createAppointment(
                AppointmentCreateRequest(
                    doctorId: selectedDoctorId,
                    date: dateString,
                    time: selectedTime,
                    reason: reason,
                    notes: notes.isEmpty ? nil : notes
                )
            )
            await appState.refreshAppointments()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}
