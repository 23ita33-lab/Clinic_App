import SwiftUI

public struct AuthView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var localization: LocalizationManager
    @EnvironmentObject private var locationManager: LocationManager

    @State private var isRegisterMode = false
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var serverURL = APIClient.shared.baseURLString
    @State private var showServerConfig = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    // Header Brand
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [.healTeal, .healIndigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 78, height: 78)
                            Image(systemName: "cross.case.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(.white)
                        }

                        Text("HealMap iOS")
                            .font(.largeTitle.weight(.heavy))
                        Text("Wound Triage • Clinic Appointments • Patient Log")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)

                    // Mode Picker
                    Picker("Mode", selection: $isRegisterMode) {
                        Text("Sign In").tag(false)
                        Text("Create Account").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if let errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(errorMessage)
                            Spacer()
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                        .padding(12)
                        .background(Color.red.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if let statusMessage {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(statusMessage)
                            Spacer()
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.healEmerald)
                        .padding(12)
                        .background(Color.healEmerald.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Form Card
                    VStack(spacing: 14) {
                        TextField("Username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        if isRegisterMode {
                            TextField("Email Address", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button {
                            Task { await submit() }
                        } label: {
                            HStack {
                                if isSubmitting {
                                    ProgressView().tint(.white)
                                }
                                Text(isRegisterMode ? "Register Account" : "Sign In to HealMap")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.healTeal)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(isSubmitting || username.isEmpty || password.isEmpty || (isRegisterMode && email.isEmpty))
                    }

                    // Quick Demo Accounts
                    if !isRegisterMode {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Quick Demo Sign-In")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)

                            HStack(spacing: 12) {
                                Button {
                                    username = "patient"
                                    password = "patient123"
                                    Task { await submit() }
                                } label: {
                                    Label("Patient Demo", systemImage: "person.fill")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.healTeal.opacity(0.12))
                                        .foregroundStyle(Color.healTeal)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }

                                Button {
                                    username = "admin"
                                    password = "admin123"
                                    Task { await submit() }
                                } label: {
                                    Label("Admin Demo", systemImage: "shield.lefthalf.filled")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.orange.opacity(0.14))
                                        .foregroundStyle(.orange)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Backend Endpoint Configuration
                    DisclosureGroup("Backend Server Connection", isExpanded: $showServerConfig) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("FastAPI Base URL (use Mac LAN IP on physical iPhone):")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("http://127.0.0.1:8000/api", text: $serverURL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(10)
                                .background(Color(.tertiarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            Button("Save Server URL") {
                                APIClient.shared.baseURLString = serverURL
                                statusMessage = "Backend URL updated to \(APIClient.shared.baseURLString)"
                            }
                            .font(.caption.weight(.bold))
                        }
                        .padding(.top, 8)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(localization.language == "en" ? "தமிழ்" : "English") {
                        localization.toggleLanguage()
                    }
                }
            }
        }
    }

    private func submit() async {
        isSubmitting = true
        errorMessage = nil
        statusMessage = nil
        APIClient.shared.baseURLString = serverURL

        do {
            if isRegisterMode {
                _ = try await APIClient.shared.register(
                    username: username,
                    email: email,
                    password: password,
                    language: localization.language
                )
                isRegisterMode = false
                statusMessage = "Account created! Signing you in..."
            }
            let res = try await APIClient.shared.login(username: username, password: password)
            localization.setLanguage(res.user.languagePreference)
            appState.setAuthenticated(user: res.user)
            await appState.refreshAllData(lat: locationManager.latitude, lng: locationManager.longitude)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}
