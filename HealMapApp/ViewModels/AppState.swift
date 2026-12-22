import Foundation
import SwiftUI

@MainActor
public final class AppState: ObservableObject {
    @Published public var isAuthenticated: Bool = false
    @Published public var currentUser: User?
    @Published public var selectedTab: Int = 0

    // Highlighted Segment 1: Clinic Appointments
    @Published public var appointments: [ClinicAppointment] = []

    // Highlighted Segment 2: Patient Logs & Clinical Summary
    @Published public var patientLogs: [PatientLogEntry] = []
    @Published public var logSummary: PatientLogSummary?

    // Core Data
    @Published public var hospitals: [Hospital] = []
    @Published public var doctors: [Doctor] = []
    @Published public var assessments: [Assessment] = []
    @Published public var reminders: [MedicineReminder] = []

    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?

    private let userStorageKey = "healmap_ios_user"
    private let offlineHospitalsKey = "healmap_ios_offline_hospitals"

    public init() {
        restoreSession()
    }

    public func restoreSession() {
        if let token = APIClient.shared.authToken, !token.isEmpty,
           let data = UserDefaults.standard.data(forKey: userStorageKey),
           let savedUser = try? JSONDecoder().decode(User.self, from: data) {
            self.currentUser = savedUser
            self.isAuthenticated = true
        }
    }

    public func setAuthenticated(user: User) {
        self.currentUser = user
        self.isAuthenticated = true
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userStorageKey)
        }
    }

    public func logout() {
        APIClient.shared.authToken = nil
        UserDefaults.standard.removeObject(forKey: userStorageKey)
        self.currentUser = nil
        self.isAuthenticated = false
        self.appointments = []
        self.patientLogs = []
        self.logSummary = nil
        self.assessments = []
        self.reminders = []
        self.selectedTab = 0
    }

    public func refreshAllData(lat: Double, lng: Double) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedAppts = APIClient.shared.getAppointments()
            async let fetchedLogs = APIClient.shared.getPatientLogs()
            async let fetchedSummary = APIClient.shared.getPatientLogSummary()
            async let fetchedHospitals = APIClient.shared.getRecommendedHospitals(lat: lat, lng: lng)
            async let fetchedDoctors = APIClient.shared.getDoctors()
            async let fetchedScans = APIClient.shared.getWoundHistory()
            async let fetchedReminders = APIClient.shared.getReminders()

            let (appts, logs, summary, hosps, docs, scans, rems) = try await (
                fetchedAppts, fetchedLogs, fetchedSummary, fetchedHospitals, fetchedDoctors, fetchedScans, fetchedReminders
            )

            self.appointments = appts
            self.patientLogs = logs
            self.logSummary = summary
            self.hospitals = hosps
            self.doctors = docs
            self.assessments = scans
            self.reminders = rems

            // Offline emergency cache
            if let encoded = try? JSONEncoder().encode(hosps) {
                UserDefaults.standard.set(encoded, forKey: offlineHospitalsKey)
            }
        } catch {
            // Fall back to cached offline hospitals if network unreachable
            if let data = UserDefaults.standard.data(forKey: offlineHospitalsKey),
               let cached = try? JSONDecoder().decode([Hospital].self, from: data) {
                self.hospitals = cached
            }
            self.errorMessage = error.localizedDescription
        }
    }

    public func refreshAppointments() async {
        do {
            appointments = try await APIClient.shared.getAppointments()
            logSummary = try? await APIClient.shared.getPatientLogSummary()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func refreshPatientLogs(category: String? = nil, severity: String? = nil) async {
        do {
            async let logsReq = APIClient.shared.getPatientLogs(category: category, severity: severity)
            async let summaryReq = APIClient.shared.getPatientLogSummary()
            let (logs, summary) = try await (logsReq, summaryReq)
            self.patientLogs = logs
            self.logSummary = summary
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
