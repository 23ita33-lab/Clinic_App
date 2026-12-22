import SwiftUI

public struct HomeDashboardView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager
    @EnvironmentObject private var locationManager: LocationManager

    @State private var showSOSAlert = false
    @State private var newMedName = ""
    @State private var newMedTime = "08:00 AM"
    @State private var showAddReminder = false

    public init() {}

    private var activeAppointmentsCount: Int {
        appState.appointments.filter { $0.status == "Confirmed" || $0.status == "Pending" }.count
    }

    private var nearestHospital: Hospital? {
        appState.hospitals.first
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Greeting Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(localization.language == "ta"
                                 ? "வணக்கம், \(appState.currentUser?.username ?? "நோயாளி")"
                                 : "Welcome, \(appState.currentUser?.username ?? "Patient")")
                                .font(.title2.weight(.bold))
                            Text(localization.t("tagline"))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if appState.currentUser?.isAdmin == true {
                            StatusBadge(text: "Admin", color: .orange)
                        }
                    }

                    // MARK: - HIGHLIGHTED 2 CORE CLINICAL SEGMENTS
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.orange)
                            Text(localization.t("highlightedPillars"))
                                .font(.headline.weight(.bold))
                            Spacer()
                            Text("PRIORITY FEATURES")
                                .font(.caption2.weight(.heavy))
                                .foregroundStyle(.secondary)
                        }

                        // Segment 1: Clinic Appointment Hub
                        HighlightedPillarCard(
                            badge: "FEATURED • SEGMENT 1",
                            title: localization.t("clinicApptHighlight"),
                            subtitle: localization.t("clinicApptSubtitle"),
                            metricValue: "\(activeAppointmentsCount)",
                            metricLabel: activeAppointmentsCount == 1 ? "active clinic visit" : "active clinic visits",
                            iconName: "calendar.badge.clock",
                            gradientColors: [Color.healTeal, Color.healDeepTeal]
                        ) {
                            appState.selectedTab = 1
                        }

                        // Segment 2: Patient Log & Vitals
                        HighlightedPillarCard(
                            badge: "FEATURED • SEGMENT 2",
                            title: localization.t("patientLogHighlight"),
                            subtitle: localization.t("patientLogSubtitle"),
                            metricValue: "\(appState.logSummary?.totalLogs ?? appState.patientLogs.count)",
                            metricLabel: "clinical log entries",
                            iconName: "list.clipboard.fill",
                            gradientColors: [Color.healIndigo, Color(red: 0.14, green: 0.21, blue: 0.54)]
                        ) {
                            appState.selectedTab = 2
                        }
                    }

                    // MARK: - Emergency SOS Banner
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(localization.t("emergencySOS"), systemImage: "sos.circle.fill")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.red)
                            Spacer()
                            StatusBadge(text: "24x7", color: .red)
                        }

                        if let nearest = nearestHospital {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(localization.language == "ta" ? nearest.nameTa : nearest.name)
                                    .font(.subheadline.weight(.semibold))
                                Text("\(String(format: "%.1f", nearest.distance ?? 1.5)) km • ~\(nearest.travelTimeMins ?? 5) mins • \(nearest.availableIcuBeds) ICU beds")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        HStack(spacing: 10) {
                            Button {
                                if let url = URL(string: "tel://108") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Label(localization.t("call108"), systemImage: "phone.fill")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.red)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Button {
                                locationManager.requestLocation()
                                showSOSAlert = true
                            } label: {
                                Label("Share GPS", systemImage: "location.fill")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.red.opacity(0.14))
                                    .foregroundStyle(.red)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    .padding()
                    .background(Color.red.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.red.opacity(0.25), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // MARK: - Clinical Tools Navigation
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Clinical Services")
                            .font(.headline.weight(.bold))

                        NavigationLink {
                            SymptomCheckerView()
                        } label: {
                            toolRow(
                                icon: "stethoscope",
                                title: localization.t("symptomChecker"),
                                subtitle: "AI triage + specialist recommendation",
                                color: .healTeal
                            )
                        }

                        NavigationLink {
                            HealthAssistantView()
                        } label: {
                            toolRow(
                                icon: "bubble.left.and.bubble.right.fill",
                                title: localization.t("aiAssistant"),
                                subtitle: "Bilingual Tamil & English clinical chat",
                                color: .healIndigo
                            )
                        }

                        if appState.currentUser?.isAdmin == true {
                            NavigationLink {
                                AdminRegistryView()
                            } label: {
                                toolRow(
                                    icon: "shield.checkered",
                                    title: localization.t("adminRegistry"),
                                    subtitle: "Inspect all patient logs, scans & appointments",
                                    color: .orange
                                )
                            }
                        }
                    }

                    // MARK: - Medicine Reminders
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label(localization.t("medicineReminders"), systemImage: "pills.fill")
                                .font(.headline.weight(.bold))
                            Spacer()
                            Button {
                                showAddReminder = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                            }
                        }

                        if appState.reminders.isEmpty {
                            Text("No medicine reminders scheduled.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(appState.reminders) { rem in
                                HStack {
                                    Image(systemName: "clock.badge.checkmark")
                                        .foregroundStyle(Color.healTeal)
                                    VStack(alignment: .leading) {
                                        Text(rem.medicineName)
                                            .font(.subheadline.weight(.semibold))
                                        Text(rem.time)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button(role: .destructive) {
                                        Task {
                                            try? await APIClient.shared.deleteReminder(id: rem.id)
                                            await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                    }
                                }
                                .padding(10)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(localization.t("appName"))
            .refreshable {
                await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(localization.language == "en" ? "Switch to தமிழ்" : "Switch to English") {
                            localization.toggleLanguage()
                        }
                        Button(localization.t("logout"), role: .destructive) {
                            appState.logout()
                        }
                    } label: {
                        Image(systemName: "person.crop.circle")
                    }
                }
            }
            .alert("Live GPS Shared", isPresented: $showSOSAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(locationManager.statusText)
            }
            .sheet(isPresented: $showAddReminder) {
                NavigationStack {
                    Form {
                        TextField("Medicine Name (e.g. Amoxicillin)", text: $newMedName)
                        TextField("Time (e.g. 08:00 AM)", text: $newMedTime)
                    }
                    .navigationTitle("Add Reminder")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showAddReminder = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                Task {
                                    _ = try? await APIClient.shared.createReminder(medicineName: newMedName, time: newMedTime)
                                    newMedName = ""
                                    showAddReminder = false
                                    await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
                                }
                            }
                            .disabled(newMedName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func toolRow(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
