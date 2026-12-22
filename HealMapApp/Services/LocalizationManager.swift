import Foundation
import SwiftUI

public final class LocalizationManager: ObservableObject {
    @Published public var language: String {
        didSet {
            UserDefaults.standard.set(language, forKey: "healmap_ios_lang")
        }
    }

    public init() {
        self.language = UserDefaults.standard.string(forKey: "healmap_ios_lang") ?? "en"
    }

    public func setLanguage(_ lang: String) {
        if lang == "ta" || lang == "en" {
            language = lang
        }
    }

    public func toggleLanguage() {
        language = (language == "en") ? "ta" : "en"
    }

    public func t(_ key: String) -> String {
        if language == "ta" {
            return ta[key] ?? en[key] ?? key
        }
        return en[key] ?? key
    }

    private let en: [String: String] = [
        "appName": "HealMap",
        "tagline": "Native iOS Care Navigator",
        "careHub": "Care Hub",
        "clinicAppointments": "Clinic Appts",
        "patientLog": "Patient Log",
        "woundScan": "Wound AI",
        "hospitals": "Hospitals",
        "highlightedPillars": "Core Clinical Modules",
        "clinicApptHighlight": "Clinic Appointment Hub",
        "clinicApptSubtitle": "Schedule doctors, view clinic timings & manage visits",
        "patientLogHighlight": "Patient Log & Vitals",
        "patientLogSubtitle": "Track daily pain, vitals, wound notes & doctor reports",
        "emergencySOS": "Emergency SOS Mode",
        "call108": "Call Ambulance (108)",
        "bookAppointment": "Book Clinic Appointment",
        "addPatientLog": "New Patient Log",
        "unifiedTimeline": "Clinical Timeline",
        "dailyLogs": "Patient Logs",
        "shareReport": "Share Doctor Report",
        "symptomChecker": "Symptom Checker",
        "aiAssistant": "AI Health Assistant",
        "medicineReminders": "Medicine Reminders",
        "adminRegistry": "Admin Control Cockpit",
        "logout": "Sign Out"
    ]

    private let ta: [String: String] = [
        "appName": "ஹீல்மேப்",
        "tagline": "iOS மருத்துவ வழிகாட்டி",
        "careHub": "முகப்பு",
        "clinicAppointments": "மருத்துவ சந்திப்பு",
        "patientLog": "நோயாளி பதிவு",
        "woundScan": "காயம் ஸ்கேன்",
        "hospitals": "மருத்துவமனைகள்",
        "highlightedPillars": "முக்கிய மருத்துவ பிரிவுகள்",
        "clinicApptHighlight": "கிளினிக் அப்பாயிண்ட்மெண்ட் மையம்",
        "clinicApptSubtitle": "மருத்துவர் சந்திப்பு, நேர அட்டவணை மற்றும் வருகை மேலாண்மை",
        "patientLogHighlight": "நோயாளி பதிவு & நலன் கண்காணிப்பு",
        "patientLogSubtitle": "தினசரி வலி, உடல் வெப்பநிலை, காய குறிப்புகள் மற்றும் மருத்துவர் அறிக்கை",
        "emergencySOS": "அவசர உதவி (SOS)",
        "call108": "ஆம்புலன்ஸ் அழைப்பு (108)",
        "bookAppointment": "மருத்துவ சந்திப்பு பதிவு",
        "addPatientLog": "புதிய நோயாளி பதிவு",
        "unifiedTimeline": "மருத்துவ காலவரிசை",
        "dailyLogs": "நோயாளி பதிவுகள்",
        "shareReport": "மருத்துவர் அறிக்கை பகிர்வு",
        "symptomChecker": "அறிகுறி பரிசோதனை",
        "aiAssistant": "AI மருத்துவ உதவியாளர்",
        "medicineReminders": "மருந்து நினைவூட்டல்",
        "adminRegistry": "நிர்வாகி கட்டுப்பாட்டு அறை",
        "logout": "வெளியேறு"
    ]
}
