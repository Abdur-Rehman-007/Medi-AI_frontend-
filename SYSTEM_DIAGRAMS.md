# Medi-AI System Diagrams

This document contains all system diagrams for the Medi-AI Medical Center Management System.

---

## 1. Use Case Diagram

```mermaid
graph TB
    subgraph "Medi-AI Medical Center System"
        subgraph "Authentication"
            UC1[Register Account]
            UC2[Verify OTP]
            UC3[Login]
            UC4[Logout]
        end
        
        subgraph "Student/Patient Features"
            UC5[Book Appointment]
            UC6[View Appointments]
            UC7[Cancel Appointment]
            UC8[Set Medicine Reminder]
            UC9[View Medicine Reminders]
            UC10[View Medical Records]
        end
        
        subgraph "Doctor Features"
            UC11[View Today's Appointments]
            UC12[View Upcoming Appointments]
            UC13[View Patient List]
            UC14[Update Appointment Status]
            UC15[Set Availability Schedule]
            UC16[View Dashboard Statistics]
            UC17[View Patient History]
        end
        
        subgraph "Admin Features"
            UC18[Manage Users]
            UC19[View System Statistics]
            UC20[Generate Reports]
            UC21[Manage Appointments]
            UC22[System Configuration]
        end
        
        subgraph "Faculty Features"
            UC23[Priority Booking]
            UC24[Extended Medical Access]
            UC25[Faculty Dashboard]
        end
    end
    
    Student((Student))
    Faculty((Faculty))
    Doctor((Doctor))
    Admin((Admin))
    
    Student --> UC1
    Student --> UC2
    Student --> UC3
    Student --> UC4
    Student --> UC5
    Student --> UC6
    Student --> UC7
    Student --> UC8
    Student --> UC9
    Student --> UC10
    
    Faculty --> UC1
    Faculty --> UC2
    Faculty --> UC3
    Faculty --> UC4
    Faculty --> UC5
    Faculty --> UC6
    Faculty --> UC7
    Faculty --> UC8
    Faculty --> UC9
    Faculty --> UC10
    Faculty --> UC23
    Faculty --> UC24
    Faculty --> UC25
    
    Doctor --> UC3
    Doctor --> UC4
    Doctor --> UC11
    Doctor --> UC12
    Doctor --> UC13
    Doctor --> UC14
    Doctor --> UC15
    Doctor --> UC16
    Doctor --> UC17
    
    Admin --> UC3
    Admin --> UC4
    Admin --> UC18
    Admin --> UC19
    Admin --> UC20
    Admin --> UC21
    Admin --> UC22
```

---

## 2. Activity Diagram - Appointment Booking Process

```mermaid
flowchart TD
    Start([Student Starts Booking]) --> Login{Logged In?}
    Login -->|No| Auth[Go to Login]
    Auth --> Login
    Login -->|Yes| Dashboard[View Dashboard]
    Dashboard --> SelectDoc[Select Doctor]
    SelectDoc --> CheckAvail[Check Doctor Availability]
    CheckAvail --> AvailFound{Slots Available?}
    
    AvailFound -->|No| NoSlots[Show 'No Slots Available']
    NoSlots --> SelectAnother{Try Another Doctor?}
    SelectAnother -->|Yes| SelectDoc
    SelectAnother -->|No| End([End])
    
    AvailFound -->|Yes| ShowSlots[Display Available Time Slots]
    ShowSlots --> SelectSlot[Student Selects Slot]
    SelectSlot --> EnterReason[Enter Reason for Visit]
    EnterReason --> ConfirmBooking[Review Booking Details]
    ConfirmBooking --> Submit{Confirm?}
    
    Submit -->|No| SelectSlot
    Submit -->|Yes| SaveDB[(Save to Database)]
    SaveDB --> SendNotif[Send Notification to Doctor]
    SendNotif --> ShowSuccess[Show Success Message]
    ShowSuccess --> UpdateUI[Update Appointment List]
    UpdateUI --> End
```

---

## 3. Login Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant UI as Login Screen
    participant Auth as Auth Service
    participant API as Backend API
    participant DB as MySQL Database
    participant JWT as JWT Service
    
    User->>UI: Enter Email & Password
    User->>UI: Click Login
    UI->>Auth: login(email, password)
    Auth->>API: POST /api/Auth/login
    
    API->>DB: Query User by Email
    DB-->>API: Return User Data
    
    alt User Not Found
        API-->>Auth: 404 Not Found
        Auth-->>UI: Error: Invalid Credentials
        UI-->>User: Show Error Message
    else User Found
        API->>API: Verify Password with BCrypt
        
        alt Password Invalid
            API-->>Auth: 401 Unauthorized
            Auth-->>UI: Error: Invalid Credentials
            UI-->>User: Show Error Message
        else Password Valid
            API->>JWT: Generate JWT Token
            JWT-->>API: Return Token (7-day expiry)
            
            API-->>Auth: 200 OK + Token + User Data
            Auth->>Auth: Save Token & User Data Locally
            Auth-->>UI: Login Success
            
            UI->>UI: Determine User Role
            
            alt Role = Student
                UI->>User: Navigate to Student Dashboard
            else Role = Faculty
                UI->>User: Navigate to Faculty Dashboard
            else Role = Doctor
                UI->>User: Navigate to Doctor Dashboard
            else Role = Admin
                UI->>User: Navigate to Admin Dashboard
            end
        end
    end
```

---

## 4. Registration & OTP Verification Flow

```mermaid
flowchart TD
    Start([User Opens App]) --> RegScreen[Registration Screen]
    RegScreen --> EnterDetails[Enter: Email, Password, Full Name, Role]
    EnterDetails --> Validate{Valid Input?}
    
    Validate -->|No| ShowError[Show Validation Error]
    ShowError --> EnterDetails
    
    Validate -->|Yes| SubmitReg[Submit Registration]
    SubmitReg --> BackendCheck{Email Exists?}
    
    BackendCheck -->|Yes| EmailExists[Show 'Email Already Registered']
    EmailExists --> EnterDetails
    
    BackendCheck -->|No| HashPass[Hash Password with BCrypt]
    HashPass --> GenerateOTP[Generate 6-Digit OTP]
    GenerateOTP --> SaveUser[(Save User to DB - Unverified)]
    SaveUser --> SaveOTP[(Save OTP with 10-min Expiry)]
    SaveOTP --> SendEmail[Send OTP via Email]
    
    SendEmail --> OTPScreen[Show OTP Verification Screen]
    OTPScreen --> EnterOTP[User Enters OTP]
    EnterOTP --> VerifyOTP{OTP Valid?}
    
    VerifyOTP -->|Expired| OTPExpired[Show 'OTP Expired']
    OTPExpired --> ResendOption{Resend OTP?}
    ResendOption -->|Yes| GenerateOTP
    ResendOption -->|No| RegScreen
    
    VerifyOTP -->|Invalid| WrongOTP[Show 'Invalid OTP']
    WrongOTP --> Attempts{Attempts < 3?}
    Attempts -->|Yes| EnterOTP
    Attempts -->|No| BlockUser[Block for 15 minutes]
    BlockUser --> RegScreen
    
    VerifyOTP -->|Valid| MarkVerified[(Update User - IsEmailVerified = true)]
    MarkVerified --> MarkOTPUsed[(Mark OTP as Used)]
    MarkOTPUsed --> GenToken[Generate JWT Token]
    GenToken --> LoginAuto[Auto Login User]
    LoginAuto --> Dashboard[Navigate to Role Dashboard]
    Dashboard --> End([End])
```

---

## 5. Data Flow Diagram - Level 0 (Context Diagram)

```mermaid
flowchart TB
    subgraph External
        Student[Student/Patient]
        Faculty[Faculty Member]
        Doctor[Doctor]
        Admin[Administrator]
        EmailSys[Email System]
    end
    
    subgraph "Medi-AI System"
        System[Medical Center Management System]
    end
    
    Student -->|Registration, Login, Book Appointment, Set Reminders| System
    System -->|Authentication Token, Appointment Confirmation, Medicine Alerts| Student
    
    Faculty -->|Registration, Login, Priority Booking, Access Records| System
    System -->|Authentication Token, Appointment Status, Medical Records| Faculty
    
    Doctor -->|Login, View Patients, Update Status, Set Availability| System
    System -->|Patient List, Statistics, Appointment Details| Doctor
    
    Admin -->|Login, Manage Users, Generate Reports, Configure System| System
    System -->|User Data, System Reports, Statistics Dashboard| Admin
    
    System -->|OTP Codes, Notifications, Reminders| EmailSys
    EmailSys -->|Delivery Status| System
```

---

## 6. Data Flow Diagram - Level 1 (Main Processes)

```mermaid
flowchart TB
    subgraph Users
        U1[Student]
        U2[Faculty]
        U3[Doctor]
        U4[Admin]
    end
    
    subgraph "Authentication Module"
        P1[1.0 User Registration]
        P2[2.0 OTP Verification]
        P3[3.0 User Login]
    end
    
    subgraph "Appointment Module"
        P4[4.0 Book Appointment]
        P5[5.0 Manage Appointments]
        P6[6.0 Doctor Availability]
    end
    
    subgraph "Medicine Module"
        P7[7.0 Medicine Reminders]
    end
    
    subgraph "Administration Module"
        P8[8.0 User Management]
        P9[9.0 Reports & Analytics]
    end
    
    subgraph "Data Stores"
        DB1[(D1: Users)]
        DB2[(D2: OTP Verifications)]
        DB3[(D3: Appointments)]
        DB4[(D4: Medicine Reminders)]
        DB5[(D5: Doctor Availability)]
    end
    
    %% Authentication Flow
    U1 & U2 -->|Registration Data| P1
    P1 -->|User Info| DB1
    P1 -->|OTP Code| DB2
    P1 -->|Verification Request| P2
    
    P2 -->|OTP Check| DB2
    P2 -->|Update Status| DB1
    P2 -->|Verified User| P3
    
    U1 & U2 & U3 & U4 -->|Login Credentials| P3
    P3 -->|Verify User| DB1
    P3 -->|JWT Token| U1 & U2 & U3 & U4
    
    %% Appointment Flow
    U1 & U2 -->|Booking Request| P4
    P4 -->|Check Availability| P6
    P6 -->|Available Slots| DB5
    P4 -->|Save Appointment| DB3
    P4 -->|Confirmation| U1 & U2
    
    U3 -->|View/Update| P5
    P5 -->|Appointment Data| DB3
    P5 -->|Updated Status| U1 & U2
    
    U3 -->|Set Schedule| P6
    P6 -->|Save Schedule| DB5
    
    %% Medicine Reminders
    U1 & U2 -->|Set Reminder| P7
    P7 -->|Save Reminder| DB4
    P7 -->|Reminder Alerts| U1 & U2
    
    %% Administration
    U4 -->|User Operations| P8
    P8 -->|User CRUD| DB1
    
    U4 -->|Request Reports| P9
    P9 -->|Query Data| DB1 & DB3 & DB4
    P9 -->|Reports| U4
```

---

## 7. Doctor Dashboard Activity Diagram

```mermaid
flowchart TD
    Start([Doctor Logs In]) --> LoadDash[Load Dashboard]
    LoadDash --> Parallel{Load Data in Parallel}
    
    Parallel --> GetToday[Get Today's Appointments]
    Parallel --> GetUpcoming[Get Upcoming Appointments]
    Parallel --> GetStats[Get Statistics]
    
    GetToday --> API1[API: /Doctor/appointments/today]
    GetUpcoming --> API2[API: /Doctor/appointments/upcoming]
    GetStats --> API3[API: /Doctor/statistics]
    
    API1 --> DB1[(Query Appointments DB)]
    API2 --> DB2[(Query Appointments DB)]
    API3 --> DB3[(Query Multiple Tables)]
    
    DB1 --> DisplayToday[Display Today's List]
    DB2 --> DisplayUpcoming[Display Upcoming List]
    DB3 --> DisplayStats[Display Statistics Cards]
    
    DisplayToday --> DashReady[Dashboard Ready]
    DisplayUpcoming --> DashReady
    DisplayStats --> DashReady
    
    DashReady --> UserAction{Doctor Action}
    
    UserAction -->|View Patient| PatientDetail[Show Patient Details]
    UserAction -->|Update Status| UpdateAppt[Update Appointment Status]
    UserAction -->|Set Availability| AvailScreen[Go to Availability Screen]
    UserAction -->|Refresh| LoadDash
    UserAction -->|Logout| End([End])
    
    PatientDetail --> ShowHistory[Display Medical History]
    ShowHistory --> UserAction
    
    UpdateAppt --> SelectStatus[Select Status: Confirmed/Completed/Cancelled]
    SelectStatus --> AddNotes[Optional: Add Notes]
    AddNotes --> SaveStatus[(Save to Database)]
    SaveStatus --> Notify[Send Notification to Patient]
    Notify --> UpdateUI[Update UI]
    UpdateUI --> UserAction
    
    AvailScreen --> SelectDay[Select Day of Week]
    SelectDay --> SetHours[Set Working Hours & Breaks]
    SetHours --> SetSlots[Set Slot Duration & Max Patients]
    SetSlots --> SaveAvail[(Save to DoctorAvailability)]
    SaveAvail --> UserAction
```

---

## 8. System Architecture Diagram

```mermaid
graph TB
    subgraph "Client Layer - Flutter App"
        UI[User Interface - Material Design 3]
        SM[State Management - GetX]
        Routes[App Routes & Navigation]
    end
    
    subgraph "Service Layer - Flutter"
        AuthSvc[Auth Service]
        APISvc[API Service - Dio]
        LocalStore[Local Storage]
    end
    
    subgraph "Network Layer"
        HTTP[HTTPS Communication]
        JWT[JWT Token Handler]
    end
    
    subgraph "Backend Layer - ASP.NET Core"
        AuthCtrl[Auth Controller]
        DoctorCtrl[Doctor Controller]
        PatientCtrl[Patient Controller]
        AdminCtrl[Admin Controller]
    end
    
    subgraph "Business Logic Layer"
        JWTSvc[JWT Service]
        EmailSvc[Email Service]
        ValidationSvc[Validation Service]
    end
    
    subgraph "Data Access Layer"
        EFCore[Entity Framework Core]
        DbContext[Application DbContext]
    end
    
    subgraph "Database Layer"
        MySQL[(MySQL 8.0+)]
    end
    
    UI --> SM
    SM --> Routes
    Routes --> AuthSvc
    Routes --> APISvc
    
    AuthSvc --> HTTP
    APISvc --> HTTP
    HTTP --> JWT
    
    JWT --> AuthCtrl
    JWT --> DoctorCtrl
    JWT --> PatientCtrl
    JWT --> AdminCtrl
    
    AuthCtrl --> JWTSvc
    AuthCtrl --> EmailSvc
    DoctorCtrl --> ValidationSvc
    PatientCtrl --> ValidationSvc
    AdminCtrl --> ValidationSvc
    
    JWTSvc --> DbContext
    EmailSvc --> DbContext
    ValidationSvc --> DbContext
    
    DbContext --> EFCore
    EFCore --> MySQL
    
    LocalStore -.->|Store Token| AuthSvc
```

---

## 9. Database Entity Relationship Diagram

```mermaid
erDiagram
    Users ||--o{ Appointments : "has as patient"
    Users ||--o{ Appointments : "has as doctor"
    Users ||--o{ MedicineReminders : "has"
    Users ||--o{ DoctorAvailability : "has"
    Users ||--o{ OTPVerifications : "receives"
    
    Users {
        int Id PK
        string Email UK
        string PasswordHash
        string FullName
        string PhoneNumber
        string Role
        string CmsId
        boolean IsEmailVerified
        datetime CreatedAt
    }
    
    OTPVerifications {
        int Id PK
        string Email FK
        string Otp
        datetime ExpiresAt
        boolean IsUsed
        datetime CreatedAt
    }
    
    Appointments {
        int Id PK
        int PatientId FK
        int DoctorId FK
        date AppointmentDate
        time AppointmentTime
        string Status
        text Reason
        datetime CreatedAt
        datetime UpdatedAt
    }
    
    MedicineReminders {
        int Id PK
        int UserId FK
        string MedicineName
        string Dosage
        string Frequency
        date StartDate
        date EndDate
        time ReminderTime
        boolean IsActive
        datetime CreatedAt
    }
    
    DoctorAvailability {
        int Id PK
        int DoctorId FK
        string DayOfWeek UK
        boolean IsAvailable
        time StartTime
        time EndTime
        time BreakStartTime
        time BreakEndTime
        int SlotDuration
        int MaxPatientsPerDay
        datetime CreatedAt
        datetime UpdatedAt
    }
```

---

## 10. Medicine Reminder Workflow

```mermaid
flowchart TD
    Start([Patient Opens Reminders]) --> ViewList[View Existing Reminders]
    ViewList --> Action{User Action}
    
    Action -->|Add New| AddScreen[Open Add Reminder Form]
    Action -->|Edit| EditScreen[Open Edit Form]
    Action -->|Delete| ConfirmDel{Confirm Delete?}
    Action -->|Back| End([End])
    
    AddScreen --> FillForm[Fill Medicine Details]
    FillForm --> EnterMed[Enter Medicine Name]
    EnterMed --> EnterDose[Enter Dosage]
    EnterDose --> SelectFreq[Select Frequency: Daily/Weekly/Custom]
    SelectFreq --> SetDates[Set Start & End Dates]
    SetDates --> SetTime[Set Reminder Time]
    SetTime --> ValidateForm{Valid Input?}
    
    ValidateForm -->|No| ShowErr[Show Validation Errors]
    ShowErr --> FillForm
    
    ValidateForm -->|Yes| SaveReminder[(Save to Database)]
    SaveReminder --> ScheduleNotif[Schedule Local Notifications]
    ScheduleNotif --> ShowSuccess[Show Success Message]
    ShowSuccess --> ViewList
    
    EditScreen --> ModifyForm[Modify Reminder Details]
    ModifyForm --> UpdateDB[(Update Database)]
    UpdateDB --> RescheduleNotif[Reschedule Notifications]
    RescheduleNotif --> ViewList
    
    ConfirmDel -->|Yes| DeleteDB[(Delete from Database)]
    ConfirmDel -->|No| ViewList
    DeleteDB --> CancelNotif[Cancel Scheduled Notifications]
    CancelNotif --> ViewList
```

---

**Document Information:**
- **Project**: Medi-AI Medical Center Management System
- **Created**: December 13, 2025
- **Version**: 1.0.0
- **Diagram Format**: Mermaid (GitHub Compatible)
