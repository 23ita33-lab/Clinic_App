import SwiftUI

@main
struct HealMapApp: App {
    @StateObject private var appState = AppState()
    
    var initialScreen: String {
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-screen"), index + 1 < args.count {
            return args[index + 1]
        }
        return "default"
    }
    
    var body: some Scene {
        WindowGroup {
            switch initialScreen {
            case "home":
                HomeDashboardView()
                    .environmentObject(appState)
            case "wound":
                WoundScanView()
                    .environmentObject(appState)
            case "hospital":
                HospitalLocatorView()
                    .environmentObject(appState)
            case "doctor":
                ClinicAppointmentView()
                    .environmentObject(appState)
            case "tools":
                ClinicalToolsViews()
                    .environmentObject(appState)
            default:
                MainTabView()
                    .environmentObject(appState)
            }
        }
    }
}
