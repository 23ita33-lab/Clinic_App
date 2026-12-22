import SwiftUI

@main
struct HealMapApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var localization = LocalizationManager()
    @StateObject private var locationManager = LocationManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(localization)
                .environmentObject(locationManager)
                .tint(Color.healTeal)
                .task {
                    localization.setLanguage(appState.currentUser?.languagePreference ?? "en")
                    if appState.isAuthenticated {
                        await appState.refreshAllData(
                            lat: locationManager.latitude,
                            lng: locationManager.longitude
                        )
                    }
                }
        }
    }
}

public struct RootView: View {
    @EnvironmentObject private var appState: AppState

    public init() {}

    public var body: some View {
        Group {
            if appState.isAuthenticated {
                MainTabView()
            } else {
                AuthView()
            }
        }
    }
}
