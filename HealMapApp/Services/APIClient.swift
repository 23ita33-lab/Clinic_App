import Foundation

public enum APIError: LocalizedError {
    case invalidURL
    case serverError(String)
    case unauthorized
    case decodingError(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid backend server URL."
        case .serverError(let msg):
            return msg
        case .unauthorized:
            return "Session expired or unauthorized. Please sign in again."
        case .decodingError(let msg):
            return "Response parsing error: \(msg)"
        }
    }
}

private struct ErrorEnvelope: Decodable {
    let detail: String?
}

public final class APIClient {
    public static let shared = APIClient()

    private let baseURLKey = "healmap_ios_base_url"
    private let tokenKey = "healmap_ios_jwt"

    public var baseURLString: String {
        get {
            UserDefaults.standard.string(forKey: baseURLKey) ?? "http://127.0.0.1:8000/api"
        }
        set {
            UserDefaults.standard.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: baseURLKey)
        }
    }

    public var authToken: String? {
        get { UserDefaults.standard.string(forKey: tokenKey) }
        set {
            if let value = newValue {
                UserDefaults.standard.set(value, forKey: tokenKey)
            } else {
                UserDefaults.standard.removeObject(forKey: tokenKey)
            }
        }
    }

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }

    // MARK: - Core Request Helpers
    private func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: Data? = nil,
        contentType: String? = "application/json"
    ) async throws -> T {
        let cleanedBase = baseURLString.hasSuffix("/") ? String(baseURLString.dropLast()) : baseURLString
        guard let url = URL(string: "\(cleanedBase)\(path)") else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        if let contentType {
            req.setValue(contentType, forHTTPHeaderField: "Content-Type")
        }
        if let token = authToken, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        req.httpBody = body

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.serverError("Invalid server response.")
        }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        if !(200...299).contains(http.statusCode) {
            if let envelope = try? decoder.decode(ErrorEnvelope.self, from: data), let detail = envelope.detail {
                throw APIError.serverError(detail)
            }
            throw APIError.serverError("HTTP \(http.statusCode)")
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }

    private func sendJSON<B: Encodable, T: Decodable>(
        _ path: String,
        method: String,
        payload: B
    ) async throws -> T {
        let data = try encoder.encode(payload)
        return try await request(path, method: method, body: data)
    }

    // MARK: - Auth
    public func login(username: String, password: String) async throws -> LoginResponse {
        let res: LoginResponse = try await sendJSON(
            "/auth/login",
            method: "POST",
            payload: LoginRequest(username: username, password: password)
        )
        self.authToken = res.accessToken
        return res
    }

    public func register(username: String, email: String, password: String, language: String) async throws -> User {
        try await sendJSON(
            "/auth/register",
            method: "POST",
            payload: RegisterRequest(username: username, email: email, password: password, languagePreference: language)
        )
    }

    public func getMe() async throws -> User {
        try await request("/auth/me")
    }

    // MARK: - Clinic Appointments (Highlighted Feature #1)
    public func getAppointments() async throws -> [ClinicAppointment] {
        try await request("/appointments")
    }
                                                                                                                                                                                                                                                                                
    public func createAppointment(_ payload: AppointmentCreateRequest) async throws -> ClinicAppointment {
        try await sendJSON("/appointments", method: "POST", payload: payload)
    }

    public func updateAppointment(id: String, payload: AppointmentUpdateRequest) async throws -> ClinicAppointment {
        try await sendJSON("/appointments/\(id)", method: "PATCH", payload: payload)
    }

    public func deleteAppointment(id: String) async throws {
        let _: [String: String] = try await request("/appointments/\(id)", method: "DELETE")
    }

    // MARK: - Patient Logs (Highlighted Feature #2)
    public func getPatientLogs(category: String? = nil, severity: String? = nil) async throws -> [PatientLogEntry] {
        var params: [String] = []
        if let category, !category.isEmpty, category != "All" {
            params.append("category=\(category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? category)")
        }
        if let severity, !severity.isEmpty, severity != "All" {
            params.append("severity=\(severity.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? severity)")
        }
        let query = params.isEmpty ? "" : "?\(params.joined(separator: "&"))"
        return try await request("/patient-logs\(query)")
    }

    public func getPatientLogSummary() async throws -> PatientLogSummary {
        try await request("/patient-logs/summary")
    }

    public func createPatientLog(_ payload: PatientLogCreateRequest) async throws -> PatientLogEntry {
        try await sendJSON("/patient-logs", method: "POST", payload: payload)
    }

    public func deletePatientLog(id: Int) async throws {
        let _: [String: String] = try await request("/patient-logs/\(id)", method: "DELETE")
    }

    // MARK: - Wound Assessments
    public func assessWound(imageData: Data, filename: String = "wound.jpg", symptoms: String?) async throws -> Assessment {
        let boundary = "Boundary-\(UUID().uuidString)"
        var body = Data()

        if let symptoms, !symptoms.isEmpty {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"symptoms\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(symptoms)\r\n".data(using: .utf8)!)
        }

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        return try await request(
            "/wounds/assess",
            method: "POST",
            body: body,
            contentType: "multipart/form-data; boundary=\(boundary)"
        )
    }

    public func getWoundHistory() async throws -> [Assessment] {
        try await request("/wounds/history")
    }

    // MARK: - Hospitals & Doctors
    public func getNearbyHospitals(lat: Double, lng: Double, specialty: String? = nil, onlyBeds: Bool = false) async throws -> [Hospital] {
        var url = "/hospitals/nearby?lat=\(lat)&lng=\(lng)"
        if let specialty, !specialty.isEmpty {
            url += "&specialty=\(specialty.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? specialty)"
        }
        if onlyBeds {
            url += "&only_available_beds=true"
        }
        return try await request(url)
    }

    public func getRecommendedHospitals(lat: Double, lng: Double, specialist: String? = nil) async throws -> [Hospital] {
        var url = "/hospitals/recommended?lat=\(lat)&lng=\(lng)"
        if let specialist, !specialist.isEmpty {
            url += "&specialist_needed=\(specialist.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? specialist)"
        }
        return try await request(url)
    }

    public func getHospitalDetails(id: String) async throws -> HospitalDetail {
        try await request("/hospitals/\(id)")
    }

    public func getDoctors() async throws -> [Doctor] {
        try await request("/doctors")
    }

    // MARK: - Symptoms, Reminders, Chat, Admin
    public func checkSymptoms(_ query: String) async throws -> SymptomCheckResult {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return try await request("/symptoms/check?symptoms_query=\(encoded)")
    }

    public func getReminders() async throws -> [MedicineReminder] {
        try await request("/reminders")
    }

    public func createReminder(medicineName: String, time: String) async throws -> MedicineReminder {
        try await sendJSON("/reminders", method: "POST", payload: ReminderCreateRequest(medicineName: medicineName, time: time))
    }

    public func deleteReminder(id: Int) async throws {
        let _: [String: String] = try await request("/reminders/\(id)", method: "DELETE")
    }

    public func getChatHistory() async throws -> [ChatMessage] {
        try await request("/chat/history")
    }

    public func sendChatMessage(message: String, language: String) async throws -> ChatMessage {
        struct ChatReq: Codable { let message: String; let language: String }
        return try await sendJSON("/chat/message", method: "POST", payload: ChatReq(message: message, language: language))
    }

    public func getAdminHistory() async throws -> [AdminAssessmentItem] {
        try await request("/admin/history")
    }

    public func getAdminPatientLogs() async throws -> [AdminPatientLogItem] {
        try await request("/admin/patient-logs")
    }

    public func getAdminAppointments() async throws -> [AdminAppointmentItem] {
        try await request("/admin/appointments")
    }
}
