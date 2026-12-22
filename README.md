# HealMap Native Swift iOS App

This directory contains the native **SwiftUI (iOS 17+)** conversion of the **HealMap AI Care Navigator**, connected directly to the FastAPI backend (`../../backend`).
 
## Highlighted Priority Segments

1. **Clinic Appointment Hub (`ClinicAppointmentView.swift`)**
   - Dedicated tab & Care Hub spotlight card.
   - Browse doctors by clinic & specialty, schedule date/time slots with visit reason and notes (`POST /api/appointments`), filter by status (`Confirmed`, `Pending`, `Completed`, `Cancelled`), update status (`PATCH /api/appointments/{id}`), delete (`DELETE /api/appointments/{id}`), and call/navigate to the clinic.

2. **Patient Log & Clinical Vitals (`PatientLogView.swift`)**
   - Dedicated tab & Care Hub spotlight card.
   - Record daily patient logs (`POST /api/patient-logs`) with pain scale (`1–10`), temperature (`°C`), blood pressure, blood sugar (`mg/dL`), category tags, severity badges, and optional linked Clinic Appointment ID.
   - Switch between **Patient Logs** and the **Unified Clinical Timeline** (`GET /api/patient-logs/summary` merging Patient Logs + Wound Assessments + Clinic Appointments), and export a **Doctor-Ready Summary** using native iOS `ShareLink`.

## How to Run (Backend + Xcode on macOS)

1. **Start the FastAPI backend** (on your machine or LAN):
   ```bash
   cd ../../backend
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   ```
2. **Generate the Xcode project** (requires macOS with Xcode 15+ and `xcodegen`):
   ```bash
   cd ios/HealMap
   xcodegen generate
   open HealMap.xcodeproj
   ```
   *(Or open `Package.swift` directly in Xcode / create a new iOS App target in Xcode and add the `HealMapApp/` folder.)*
3. **Backend URL**:
   - In iOS Simulator on the same Mac, leave the default URL `http://127.0.0.1:8000/api`.
   - On a physical iPhone or remote Windows/Mac backend, tap **Backend Server Connection** on the sign-in screen and enter `http://<YOUR_HOST_IP>:8000/api`.
4. **Demo Credentials**:
   - Patient: `patient` / `patient123`
   - Admin: `admin` / `admin123`
