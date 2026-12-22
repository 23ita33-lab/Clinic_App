import Foundation
import CoreLocation

@MainActor
public final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    // Default Chennai fallback so Simulator works immediately
    @Published public var latitude: Double = 13.0827
    @Published public var longitude: Double = 80.2707
    @Published public var statusText: String = "Chennai Default (13.0827, 80.2707)"
    @Published public var isUsingLiveGPS: Bool = false

    public override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    public func requestLocation() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    public nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        Task { @MainActor in
            self.latitude = loc.coordinate.latitude
            self.longitude = loc.coordinate.longitude
            self.isUsingLiveGPS = true
            self.statusText = String(format: "Live GPS (%.4f, %.4f)", self.latitude, self.longitude)
        }
    }

    public nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.isUsingLiveGPS = false
            self.statusText = "Using Chennai Default (GPS unavailable)"
        }
    }
}
