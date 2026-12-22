import Foundation

// MARK: - Auth & User
public struct User: Codable, Identifiable, Equatable {
    public var id: Int?
    public let username: String
    public let email: String
    public let languagePreference: String
    public let emergencyContactPhone: String?
    public let isAdmin: Bool
    public let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, username, email
        case languagePreference = "language_preference"
        case emergencyContactPhone = "emergency_contact_phone"
        case isAdmin = "is_admin"
        case createdAt = "created_at"
    }
}

public struct LoginRequest: Codable {
    public let username: String
    public let password: String
}

public struct RegisterRequest: Codable {
    public let username: String
    public let email: String
    public let password: String
    public let languagePreference: String

    enum CodingKeys: String, CodingKey {
        case username, email, password
        case languagePreference = "language_preference"
    }
}

public struct LoginResponse: Codable {
    public let accessToken: String
    public let tokenType: String
    public let user: User

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case user
    }
}

// MARK: - Wound Assessments
public struct Assessment: Codable, Identifiable {
    public let id: Int
    public let userId: Int
    public let imagePath: String?
    public let symptoms: String?
    public let severity: String
    public let healingDays: Int
    public let remediesEn: String?
    public let remediesTa: String?
    public let woundTypeEn: String?
    public let woundTypeTa: String?
    public let confidenceScore: Double?
    public let infectionProbability: Double?
    public let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, symptoms, severity
        case userId = "user_id"
        case imagePath = "image_path"
        case healingDays = "healing_days"
        case remediesEn = "remedies_en"
        case remediesTa = "remedies_ta"
        case woundTypeEn = "wound_type_en"
        case woundTypeTa = "wound_type_ta"
        case confidenceScore = "confidence_score"
        case infectionProbability = "infection_probability"
        case createdAt = "created_at"
    }
}

// MARK: - Hospitals & Doctors
public struct Hospital: Codable, Identifiable, Equatable {
    public let id: String
    public let name: String
    public let nameTa: String
    public let city: String
    public let address: String
    public let addressTa: String
    public let latitude: Double
    public let longitude: Double
    public let contact: String
    public let alternatePhone: String?
    public let email: String?
    public let website: String?
    public let specialtyWoundCare: Bool
    public let specialtyBurns: Bool
    public let specialtyEmergency: Bool
    public let totalIcuBeds: Int?
    public let availableIcuBeds: Int
    public let totalGeneralBeds: Int?
    public let availableGeneralBeds: Int
    public let rating: Double
    public let chatAvailable: Bool
    public let distance: Double?
    public let travelTimeMins: Int?
    public let score: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, city, address, latitude, longitude, contact, email, website, rating, distance, score
        case nameTa = "name_ta"
        case addressTa = "address_ta"
        case alternatePhone = "alternate_phone"
        case specialtyWoundCare = "specialty_wound_care"
        case specialtyBurns = "specialty_burns"
        case specialtyEmergency = "specialty_emergency"
        case totalIcuBeds = "total_icu_beds"
        case availableIcuBeds = "available_icu_beds"
        case totalGeneralBeds = "total_general_beds"
        case availableGeneralBeds = "available_general_beds"
        case chatAvailable = "chat_available"
        case travelTimeMins = "travel_time_mins"
    }
}

public struct DoctorSchedule: Codable, Identifiable, Hashable {
    public var id: String { "\(day)-\(startTime)-\(endTime)" }
    public let day: String
    public let startTime: String
    public let endTime: String
    public let status: String

    enum CodingKeys: String, CodingKey {
        case day, status
        case startTime = "start_time"
        case endTime = "end_time"
    }
}

public struct Doctor: Codable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let nameTa: String
    public let hospitalId: String?
    public let departmentId: String?
    public let experience: String?
    public let qualification: String?
    public let specialty: String
    public let specialtyTa: String
    public let onlineStatus: Bool
    public let contact: String
    public let rating: Double
    public let schedules: [DoctorSchedule]?

    enum CodingKeys: String, CodingKey {
        case id, name, experience, qualification, specialty, contact, rating, schedules
        case nameTa = "name_ta"
        case hospitalId = "hospital_id"
        case departmentId = "department_id"
        case specialtyTa = "specialty_ta"
        case onlineStatus = "online_status"
    }
}

public struct HospitalFacility: Codable {
    public let icu: String
    public let traumaCenter: String
    public let pharmacy: String
    public let lab: String
    public let ambulance: String
    public let bloodBank: String
    public let scanningDiagnostic: String?
    public let bloodTest: String?

    enum CodingKeys: String, CodingKey {
        case icu, pharmacy, lab, ambulance
        case traumaCenter = "trauma_center"
        case bloodBank = "blood_bank"
        case scanningDiagnostic = "scanning_diagnostic"
        case bloodTest = "blood_test"
    }
}

public struct EmergencyContact: Codable {
    public let ambulance: String
    public let emergency: String
    public let police: String
    public let fire: String
}

public struct HospitalDetail: Codable, Identifiable {
    public let id: String
    public let name: String
    public let nameTa: String
    public let city: String
    public let address: String
    public let addressTa: String
    public let latitude: Double
    public let longitude: Double
    public let contact: String
    public let alternatePhone: String?
    public let email: String?
    public let website: String?
    public let rating: Double
    public let chatAvailable: Bool
    public let availableIcuBeds: Int
    public let availableGeneralBeds: Int
    public let doctors: [Doctor]
    public let facility: HospitalFacility?
    public let emergency: EmergencyContact?

    enum CodingKeys: String, CodingKey {
        case id, name, city, address, latitude, longitude, contact, email, website, rating, doctors, facility, emergency
        case nameTa = "name_ta"
        case addressTa = "address_ta"
        case alternatePhone = "alternate_phone"
        case chatAvailable = "chat_available"
        case availableIcuBeds = "available_icu_beds"
        case availableGeneralBeds = "available_general_beds"
    }
}

// MARK: - HIGHLIGHTED SEGMENT 1: Clinic Appointments
public struct ClinicAppointment: Codable, Identifiable, Equatable {
    public let id: String
    public let userId: Int
    public let doctorId: String
    public let hospitalId: String?
    public let doctorName: String?
    public let doctorNameTa: String?
    public let doctorSpecialty: String?
    public let hospitalName: String?
    public let hospitalNameTa: String?
    public let hospitalCity: String?
    public let hospitalContact: String?
    public let date: String
    public let time: String
    public let reason: String?
    public let notes: String?
    public let status: String
    public let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, date, time, reason, notes, status
        case userId = "user_id"
        case doctorId = "doctor_id"
        case hospitalId = "hospital_id"
        case doctorName = "doctor_name"
        case doctorNameTa = "doctor_name_ta"
        case doctorSpecialty = "doctor_specialty"
        case hospitalName = "hospital_name"
        case hospitalNameTa = "hospital_name_ta"
        case hospitalCity = "hospital_city"
        case hospitalContact = "hospital_contact"
        case createdAt = "created_at"
    }
}

public struct AppointmentCreateRequest: Codable {
    public let doctorId: String
    public let date: String
    public let time: String
    public let reason: String?
    public let notes: String?

    enum CodingKeys: String, CodingKey {
        case doctorId = "doctor_id"
        case date, time, reason, notes
    }
}

public struct AppointmentUpdateRequest: Codable {
    public let date: String?
    public let time: String?
    public let reason: String?
    public let notes: String?
    public let status: String?
}

// MARK: - HIGHLIGHTED SEGMENT 2: Patient Logs
public struct PatientLogEntry: Codable, Identifiable, Equatable {
    public let id: Int
    public let userId: Int
    public let title: String
    public let category: String
    public let severity: String
    public let painLevel: Int
    public let temperatureC: Double?
    public let bloodPressure: String?
    public let bloodSugarMgdl: Int?
    public let notes: String
    public let linkedAppointmentId: String?
    public let loggedAt: String

    enum CodingKeys: String, CodingKey {
        case id, title, category, severity, notes
        case userId = "user_id"
        case painLevel = "pain_level"
        case temperatureC = "temperature_c"
        case bloodPressure = "blood_pressure"
        case bloodSugarMgdl = "blood_sugar_mgdl"
        case linkedAppointmentId = "linked_appointment_id"
        case loggedAt = "logged_at"
    }
}

public struct PatientLogCreateRequest: Codable {
    public let title: String
    public let category: String
    public let severity: String
    public let painLevel: Int
    public let temperatureC: Double?
    public let bloodPressure: String?
    public let bloodSugarMgdl: Int?
    public let notes: String
    public let linkedAppointmentId: String?

    enum CodingKeys: String, CodingKey {
        case title, category, severity, notes
        case painLevel = "pain_level"
        case temperatureC = "temperature_c"
        case bloodPressure = "blood_pressure"
        case bloodSugarMgdl = "blood_sugar_mgdl"
        case linkedAppointmentId = "linked_appointment_id"
    }
}

public struct ClinicalTimelineItem: Codable, Identifiable {
    public let id: String
    public let recordType: String
    public let title: String
    public let subtitle: String
    public let severity: String
    public let notes: String
    public let timestamp: String

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, severity, notes, timestamp
        case recordType = "record_type"
    }
}

public struct PatientLogSummary: Codable {
    public let totalLogs: Int
    public let urgentLogs: Int
    public let totalScans: Int
    public let totalAppointments: Int
    public let avgPainLevel: Double
    public let timeline: [ClinicalTimelineItem]

    enum CodingKeys: String, CodingKey {
        case timeline
        case totalLogs = "total_logs"
        case urgentLogs = "urgent_logs"
        case totalScans = "total_scans"
        case totalAppointments = "total_appointments"
        case avgPainLevel = "avg_pain_level"
    }
}

// MARK: - Symptoms, Reminders, Chat, Admin
public struct SymptomCheckResult: Codable {
    public let condition: String
    public let specialist: String
    public let risk: String
    public let advice: String
}

public struct MedicineReminder: Codable, Identifiable, Equatable {
    public let id: Int
    public let userId: Int
    public let medicineName: String
    public let time: String
    public let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id, time
        case userId = "user_id"
        case medicineName = "medicine_name"
        case isActive = "is_active"
    }
}

public struct ReminderCreateRequest: Codable {
    public let medicineName: String
    public let time: String

    enum CodingKeys: String, CodingKey {
        case medicineName = "medicine_name"
        case time
    }
}

public struct ChatMessage: Codable, Identifiable, Equatable {
    public let id: Int
    public let userId: Int
    public let message: String
    public let sender: String
    public let language: String
    public let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, message, sender, language
        case userId = "user_id"
        case createdAt = "created_at"
    }
}

public struct AdminAssessmentItem: Codable, Identifiable {
    public let id: Int
    public let userId: Int
    public let username: String
    public let imagePath: String?
    public let symptoms: String?
    public let severity: String
    public let healingDays: Int
    public let woundTypeEn: String?
    public let confidenceScore: Double?
    public let infectionProbability: Double?
    public let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, username, symptoms, severity
        case userId = "user_id"
        case imagePath = "image_path"
        case healingDays = "healing_days"
        case woundTypeEn = "wound_type_en"
        case confidenceScore = "confidence_score"
        case infectionProbability = "infection_probability"
        case createdAt = "created_at"
    }
}

public struct AdminPatientLogItem: Codable, Identifiable {
    public let id: Int
    public let userId: Int
    public let username: String
    public let title: String
    public let category: String
    public let severity: String
    public let painLevel: Int
    public let notes: String
    public let loggedAt: String

    enum CodingKeys: String, CodingKey {
        case id, username, title, category, severity, notes
        case userId = "user_id"
        case painLevel = "pain_level"
        case loggedAt = "logged_at"
    }
}

public struct AdminAppointmentItem: Codable, Identifiable {
    public let id: String
    public let username: String?
    public let doctorName: String?
    public let hospitalName: String?
    public let date: String
    public let time: String
    public let reason: String?
    public let status: String

    enum CodingKeys: String, CodingKey {
        case id, username, date, time, reason, status
        case doctorName = "doctor_name"
        case hospitalName = "hospital_name"
    }
}
