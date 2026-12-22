import SwiftUI

public struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager

    public init() {}

    public var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeDashboardView()
                .tabItem {
                    Label(localization.t("careHub"), systemImage: "heart.text.square.fill")
                }
                .tag(0)

            // HIGHLIGHTED SEGMENT 1: Clinic Appointments
            ClinicAppointmentView()
                .tabItem {
                    Label(localization.t("clinicAppointments"), systemImage: "calendar.badge.clock")
                }
                .badge(appState.appointments.filter { $0.status != "Cancelled" && $0.status != "Completed" }.count)
                .tag(1)

            // HIGHLIGHTED SEGMENT 2: Patient Log & Clinical Vitals
            PatientLogView()
                .tabItem {
                    Label(localization.t("patientLog"), systemImage: "list.clipboard.fill")
                }
                .badge(appState.logSummary?.urgentLogs ?? 0)
                .tag(2)

            WoundScanView()
                .tabItem {
                    Label(localization.t("woundScan"), systemImage: "camera.viewfinder")
                }
                .tag(3)

            HospitalLocatorView()
                .tabItem {
                    Label(localization.t("hospitals"), systemImage: "cross.circle.fill")
                }
                .tag(4)
        }
    }
}
