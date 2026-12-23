import SwiftUI

@main
struct HealMapApp: App {
    @StateObject private var appState = AppState()

    var initialScreen: String {
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-screen"), index + 1 < args.count {
            return args[index + 1].lowercased()
        }
        return "default"
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch initialScreen {
                case "auth":
                    AuthView()
                case "home":
                    HomeDashboardView()
                case "patient_log":
                    PatientLogView()
                case "wound":
                    WoundScanView()
                case "hospital":
                    HospitalLocatorView()
                case "doctor":
                    ClinicAppointmentView()
                case "tools":
                    SymptomCheckerView()
                default:
                    if appState.isAuthenticated {
                        MainTabView()
                    } else {
                        AuthView()
                    }
                }
            }
            .environmentObject(appState)
        }
    }
}
