import SwiftUI
import MapKit

public struct HospitalLocatorView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager
    @EnvironmentObject private var locationManager: LocationManager

    @State private var searchText = ""
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 13.0827, longitude: 80.2707),
            span: MKCoordinateSpan(latitudeDelta: 0.25, longitudeDelta: 0.25)
        )
    )

    public init() {}

    private var filteredHospitals: [Hospital] {
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            return appState.hospitals
        }
        let q = searchText.lowercased()
        return appState.hospitals.filter {
            $0.name.lowercased().contains(q) || $0.city.lowercased().contains(q) || $0.address.lowercased().contains(q)
        }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // GPS Header Bar
                    HStack {
                        Image(systemName: locationManager.isUsingLiveGPS ? "location.fill" : "location")
                            .foregroundStyle(Color.healTeal)
                        Text(locationManager.statusText)
                            .font(.caption.weight(.medium))
                        Spacer()
                        Button("Use GPS") {
                            locationManager.requestLocation()
                            Task {
                                await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
                            }
                        }
                        .font(.caption.weight(.bold))
                    }
                    .padding(10)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Native MapKit Preview
                    Map(position: $cameraPosition) {
                        ForEach(filteredHospitals) { hosp in
                            Marker(hosp.name, coordinate: CLLocationCoordinate2D(latitude: hosp.latitude, longitude: hosp.longitude))
                                .tint(Color.healTeal)
                        }
                    }
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Ranked Readiness List
                    ForEach(filteredHospitals) { hosp in
                        NavigationLink {
                            HospitalDetailView(hospitalId: hosp.id)
                        } label: {
                            hospitalCard(hosp)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(localization.t("hospitals"))
            .searchable(text: $searchText, prompt: "Search hospital or city (Chennai, Madurai...)")
            .refreshable {
                await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
            }
        }
    }

    private func hospitalCard(_ hosp: Hospital) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(localization.language == "ta" ? hosp.nameTa : hosp.name)
                        .font(.headline)
                    Text(localization.language == "ta" ? hosp.addressTa : hosp.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let score = hosp.score {
                    StatusBadge(text: "Score \(score)", color: .healTeal)
                }
            }

            HStack(spacing: 12) {
                Label("\(String(format: "%.1f", hosp.distance ?? 0)) km", systemImage: "car.fill")
                Label("~\(hosp.travelTimeMins ?? 5) min", systemImage: "clock.fill")
                Label("ICU: \(hosp.availableIcuBeds)", systemImage: "bed.double.fill")
                Label("⭐ \(String(format: "%.1f", hosp.rating))", systemImage: "star.fill")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

public struct HospitalDetailView: View {
    public let hospitalId: String

    @EnvironmentObject private var localization: LocalizationManager
    @State private var detail: HospitalDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var bookingDoctorId: String?

    public init(hospitalId: String) {
        self.hospitalId = hospitalId
    }

    public var body: some View {
        ScrollView {
            if isLoading {
                ProgressView("Loading Hospital Directory...")
                    .padding(.top, 50)
            } else if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).padding()
            } else if let detail {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(localization.language == "ta" ? detail.nameTa : detail.name)
                                .font(.title2.weight(.bold))
                            Spacer()
                            StatusBadge(text: "⭐ \(String(format: "%.1f", detail.rating))", color: .orange)
                        }
                        Text(localization.language == "ta" ? detail.addressTa : detail.address)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 10) {
                            Button {
                                if let url = URL(string: "tel://\(detail.contact.filter { $0.isNumber || $0 == "+" })") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Label(detail.contact, systemImage: "phone.fill")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.healTeal)
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }

                            Button {
                                if let url = URL(string: "http://maps.apple.com/?daddr=\(detail.latitude),\(detail.longitude)") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Label("Apple Maps", systemImage: "map.fill")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.healIndigo.opacity(0.14))
                                    .foregroundStyle(Color.healIndigo)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if let fac = detail.facility {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Diagnostic & Clinical Facilities")
                                .font(.headline.weight(.bold))
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                facilityBadge("ICU Ward", fac.icu)
                                facilityBadge("Trauma", fac.traumaCenter)
                                facilityBadge("CT/MRI Scan", fac.scanningDiagnostic ?? "Yes")
                                facilityBadge("Blood Test", fac.bloodTest ?? "Yes")
                                facilityBadge("Blood Bank", fac.bloodBank)
                                facilityBadge("24/7 Pharmacy", fac.pharmacy)
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Specialists & Consultation Timings")
                            .font(.headline.weight(.bold))

                        ForEach(detail.doctors) { doc in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(localization.language == "ta" ? doc.nameTa : doc.name)
                                            .font(.subheadline.weight(.bold))
                                        Text("\(doc.specialty) • \(doc.experience ?? "") • \(doc.qualification ?? "")")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button("Book") {
                                        bookingDoctorId = doc.id
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.small)
                                }

                                if let schedules = doc.schedules, !schedules.isEmpty {
                                    ForEach(schedules) { sch in
                                        Text("\(sch.day): \(sch.startTime) – \(sch.endTime) (\(sch.status))")
                                            .font(.caption2)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color(.tertiarySystemGroupedBackground))
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Hospital Profile")
        .task {
            do {
                detail = try await APIClient.shared.getHospitalDetails(id: hospitalId)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
        .sheet(item: Binding(
            get: { bookingDoctorId.map { SelectedDoc(id: $0) } },
            set: { bookingDoctorId = $0?.id }
        )) { sel in
            BookAppointmentSheet(initialHospitalId: hospitalId, initialDoctorId: sel.id)
        }
    }

    private func facilityBadge(_ label: String, _ value: String) -> some View {
        HStack {
            Image(systemName: value.lowercased() == "yes" ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(value.lowercased() == "yes" ? Color.healEmerald : .gray)
            Text(label)
                .font(.caption.weight(.medium))
            Spacer()
        }
        .padding(8)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct SelectedDoc: Identifiable {
    let id: String
}
